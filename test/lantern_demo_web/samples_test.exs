defmodule LanternDemoWeb.SamplesTest do
  @moduledoc """
  Every sample on the site, used as a visitor would: the template and what the page says it
  needs go into an empty LiveView. It compiles without a warning, renders, and answers every
  event that its buttons, forms and handlers have.
  """
  use ExUnit.Case, async: true

  alias LanternDemoWeb.Site.{Catalog, Needs}

  @samples for c <- Catalog.all(),
               c.ready,
               example <- c.examples.examples(),
               do:
                 {c.slug, example.name,
                  Module.concat(__MODULE__, Macro.camelize(String.replace("#{c.slug}_#{example.name}", "-", "_")))}

  # What the browser sends for an event that the hook of a component sends, one map per time.
  @params %{
    {"accordion", "toggle"} => [%{"value" => ["checkout-payment"]}],
    {"alert-dialog", "delete-workspace"} => [%{"confirm" => "Acme"}],
    {"board", "move"} => [%{"ids" => ["2"], "from" => "review", "to" => "closed"}],
    {"board", "sort"} => [%{"ids" => ["Tape"], "to" => "packing", "before_id" => "Boxes"}],
    {"calendar", "pick-day"} => [%{"value" => "2026-12-24"}],
    # LiveViewTest finds no file input outside its form.
    {"file-upload", "cancel-paper"} => [],
    {"file-upload", "cancel-folder"} => [],
    {"records-table", "sort"} => [%{"by" => "strength", "dir" => "desc"}, %{"by" => "name", "dir" => "asc"}],
    {"select", "state"} => [%{"value" => ["done"]}],
    {"selection-actions", "rewrite"} => [
      %{"action" => "shorten", "text" => "all weekend", "before" => "Pistachio holds the top slot "},
      %{"action" => "retry"},
      %{"action" => "keep"}
    ],
    {"sortable", "archive"} => [%{"ids" => ["Invoice"], "to" => "archive"}],
    {"sortable", "drop"} => [%{"ids" => ["Export to CSV"], "to" => "doing", "before_id" => nil}],
    {"sortable", "sort-checks"} => [%{"ids" => ["Stock"], "before_id" => "Address"}],
    {"sortable", "sort-steps"} => [%{"ids" => ["Release"], "before_id" => "Build"}],
    # Their buttons are hidden until the plan waits, a few seconds after "run".
    {"task-plan", "approve"} => [],
    {"task-plan", "skip"} => [],
    {"task-plan", "edit"} => [%{"steps" => [%{"id" => "sales", "title" => "Pull the sales"}]}],
    {"tree", "toggle"} => [%{"id" => "lib", "expanded" => false}, %{"id" => "lib", "expanded" => true}],
    {"tree", "toggle-folder"} => [%{"id" => "notes", "expanded" => true}],
    {"tree", "toggle-region"} => [%{"id" => "frankfurt", "expanded" => false}]
  }

  defmodule Router do
    use Phoenix.Router, helpers: false
    import Phoenix.LiveView.Router

    pipeline(:browser, do: plug(:fetch_session))

    scope "/" do
      pipe_through(:browser)

      for {slug, name, module} <- Module.get_attribute(LanternDemoWeb.SamplesTest, :samples),
          do: live("/samples/#{slug}/#{name}", module)
    end
  end

  defmodule Endpoint do
    use Phoenix.Endpoint, otp_app: :lantern_demo
    plug(Plug.Session, store: :cookie, key: "_samples", signing_salt: "samples-samples")
    plug(Router)
  end

  import Phoenix.ConnTest
  import Phoenix.LiveViewTest

  @endpoint Endpoint

  setup_all do
    Application.put_env(:lantern_demo, Endpoint,
      secret_key_base: String.duplicate("s", 64),
      pubsub_server: LanternDemo.PubSub,
      live_view: [signing_salt: "samples-samples"],
      render_errors: [formats: [html: LanternDemoWeb.ErrorHTML], layout: false]
    )

    start_supervised!(Endpoint)

    found =
      Catalog.all()
      |> Enum.filter(& &1.ready)
      |> Task.async_stream(&compile/1, timeout: :infinity, ordered: false)
      |> Enum.flat_map(fn {:ok, found} -> found end)
      |> Map.new()

    %{found: found}
  end

  for {slug, name, _module} <- @samples do
    @tag slug: slug, name: name
    test "#{slug} #{name}", %{found: found} do
      %{warnings: warnings, code: code} = found[{unquote(slug), unquote(name)}]
      assert warnings == []
      refute String.replace(code, "defmodule LanternDemoWeb", "") =~ "LanternDemo"
      # A class of this site has no rules in another app.
      assert Regex.scan(~r/class="(?!lui-)[^"]*"/, code) == []

      {:ok, view, _html} = live(build_conn(), "/samples/#{unquote(slug)}/#{unquote(name)}")
      choose_files(view)
      used = use_page(view, for({{unquote(slug), event}, _} <- @params, do: {event, nil}), 0)

      for {event, params} <- handled(code),
          event not in used or @params[{unquote(slug), event}],
          params <- @params[{unquote(slug), event}] || [params],
          do: render_hook(view, event, params)

      # A later step of an assign that plays.
      for [_, name] <- Regex.scan(~r/play\(socket, :(\w+)/, code),
          do: send(view.pid, {:play, String.to_existing_atom(name), [{0, []}]})

      render(view)
    end
  end

  defp compile(component) do
    for example <- component.examples.examples() do
      {_, _, module} = Enum.find(@samples, &match?({_, _, _}, &1) && elem(&1, 0) == component.slug && elem(&1, 1) == example.name)
      needs = Needs.of(component.examples, example.name)

      code =
        """
        defmodule #{inspect(module)} do
          use Phoenix.LiveView
          use LanternUI
          alias Phoenix.LiveView.JS

        #{needs && needs.code}

          def render(assigns) do
            ~H\"""
            #{String.replace(example.source, "\n", "\n    ")}
            \"""
          end
        end
        """
        |> String.replace("/components/#{component.slug}", "/samples/#{component.slug}/#{example.name}")

      {result, diagnostics} =
        Code.with_diagnostics(fn ->
          try do
            Code.compile_string(code, "#{component.slug}_#{example.name}.ex")
          rescue
            error -> Exception.message(error)
          end
        end)

      warnings = for d <- diagnostics, not String.contains?(d.message, "unused alias JS"), do: d.message
      warnings = if is_binary(result), do: [result | warnings], else: warnings
      {{component.slug, example.name}, %{warnings: warnings, code: code}}
    end
  end

  defp choose_files(view) do
    for form <- view |> render() |> LazyHTML.from_fragment() |> LazyHTML.query("form[id]"),
        input <- LazyHTML.query(form, "input[type=file]") do
      [id] = LazyHTML.attribute(form, "id")
      [name] = LazyHTML.attribute(input, "name")
      accept = List.first(LazyHTML.attribute(input, "accept")) || ""
      type = if accept =~ "pdf", do: "application/pdf", else: "image/png"
      file = %{name: "a.#{Path.basename(type)}", content: "a", type: type}
      view |> file_input("##{id}", String.to_existing_atom(name), [file]) |> render_upload(file.name)
    end
  end

  # Presses and fills in what is on the page, and looks again after each, up to 40 times.
  # Returns the events that it sent.
  defp use_page(view, done, count) do
    next = view |> render() |> LazyHTML.from_fragment() |> offered() |> Enum.find(&(&1 not in done and {elem(&1, 0), nil} not in done))

    if next && count < 40 do
      {event, params} = next
      render_hook(view, event, params)
      use_page(view, [next | done], count + 1)
    else
      Enum.map(done, &elem(&1, 0))
    end
  end

  defp offered(html) do
    for kind <- ~w(click change submit blur focus keydown window-keydown click-away),
        element <- LazyHTML.query(html, "[phx-#{kind}]"),
        kind != "submit" or Enum.any?(LazyHTML.query(element, "[type=submit], button:not([type])")),
        [value] = LazyHTML.attribute(element, "phx-#{kind}"),
        {event, pushed} <- pushes(value),
        do: {event, element |> sent(kind) |> Map.merge(pushed)}
  end

  defp pushes("[" <> _ = js),
    do: for(["push", %{"event" => event} = args] <- Jason.decode!(js), do: {event, args["value"] || %{}})

  defp pushes(event), do: [{event, %{}}]

  defp sent(element, kind) do
    [{tag, attrs, _}] = LazyHTML.to_tree(element)
    values = for {"phx-value-" <> name, value} <- attrs, into: %{}, do: {name, value}
    fields = if tag == "form", do: LazyHTML.query(element, "[name]"), else: element

    query =
      for field <- fields, [name] <- [LazyHTML.attribute(field, "name")], tag == "form" or kind == "change" do
        {tag, attrs, _} = field |> LazyHTML.to_tree() |> hd()
        attrs = Map.new(attrs)

        cond do
          attrs["type"] in ~w(checkbox radio) and not Map.has_key?(attrs, "checked") -> nil
          tag == "select" -> {name, field |> LazyHTML.query("option[selected]") |> LazyHTML.attribute("value") |> List.first() || ""}
          tag == "textarea" -> {name, LazyHTML.text(field)}
          true -> {name, attrs["value"] || ""}
        end
      end

    # A button sends its value too.
    values = if kind == "click" and tag in ~w(button input), do: Map.put_new(values, "value", Map.new(attrs)["value"] || ""), else: values

    query |> Enum.filter(& &1) |> URI.encode_query() |> Plug.Conn.Query.decode() |> Map.merge(values)
  end

  # Every clause of `handle_event` with params that fit its pattern.
  defp handled(code) do
    {_, found} =
      Macro.prewalk(Code.string_to_quoted!(code), [], fn
        {:handle_event, _, [event, params, _socket]} = node, acc when is_binary(event) ->
          {node, [{event, named(fit(params))} | acc]}

        node, acc ->
          {node, acc}
      end)

    Enum.reverse(found)
  end

  defp named(params), do: if(is_map(params), do: params, else: %{})

  defp fit({:%{}, _, pairs}), do: Map.new(pairs, fn {key, value} -> {key, fit(value)} end)
  defp fit({:=, _, [left, right]}), do: if(is_map(fit(left)), do: fit(left), else: fit(right))
  defp fit({_, _, _}), do: "1"
  defp fit(value), do: value
end
