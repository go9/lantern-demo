defmodule LanternDemoWeb.SiteTest do
  use ExUnit.Case, async: true

  import Phoenix.ConnTest
  import Phoenix.LiveViewTest

  alias LanternDemoWeb.Site.Catalog

  @endpoint LanternDemoWeb.Endpoint

  defp page(path), do: build_conn() |> get(path) |> html_response(200)

  # Rubric item A9. A component on the site has examples that run, their code and its attributes.
  test "every component has three examples, their code, its attributes and one marked entry" do
    for component <- Catalog.all() do
      document = component.path |> page() |> LazyHTML.from_document()
      count = fn selector -> document |> LazyHTML.query(selector) |> Enum.count() end
      examples = component.examples.examples()

      assert length(examples) >= 3, component.name

      for %{name: name, source: source} <- examples do
        shown = document |> LazyHTML.query("#code-#{name}") |> LazyHTML.text()
        assert shown == source, "#{component.name} #{name}"
        assert source == LanternDemoWeb.Site.Example.format(source), "#{component.name} #{name}"

        if name in component.examples.framed() do
          [src] =
            document |> LazyHTML.query("#example-#{name} iframe") |> LazyHTML.attribute("src")

          assert src |> page() |> LazyHTML.from_document() |> LazyHTML.query(".framed *") |> Enum.any?()
        else
          assert count.("#example-#{name} .stage *") > 0, "#{component.name} #{name}"
        end
      end

      ids = document |> LazyHTML.query("[id]") |> LazyHTML.attribute("id")
      assert ids -- Enum.uniq(ids) == [], component.name

      names = document |> LazyHTML.query("#attributes td:first-child") |> LazyHTML.text()
      assert Catalog.functions(component) != [], component.name

      for {_, spec} <- Catalog.functions(component),
          attr <- spec.attrs,
          do: assert(names =~ to_string(attr.name), component.name)

      marked = LazyHTML.query(document, "#site-sidebar a[aria-current=page]")
      assert LazyHTML.attribute(marked, "href") == [component.path]
    end
  end

  test "every component of the library has a finished page" do
    pages = for component <- Catalog.all(), do: component.module
    modules = Enum.uniq(Map.values(LanternUI.__components__()))
    # Agent parts that are still to be built are not in the library's list of components.
    assert modules -- pages == []
  end

  test "everyday words find the component" do
    first = fn query -> hd(Catalog.search(query)).name end
    assert first.("combobox") == "Autocomplete"
    assert "Sheet" in Enum.map(Enum.take(Catalog.search("drawer"), 2), & &1.name)
    assert first.("date range") == "Date picker"
    assert first.("snackbar") == "Toast"
    assert first.("row_navigate") == "Data table"
    assert Catalog.search("zzzz") == []
  end

  test "every link in the sidebar leads to its page and marks it" do
    for %{path: path} <- Catalog.all() ++ Catalog.pages(), path not in ["/db", "/storage"] do
      marked =
        path
        |> page()
        |> LazyHTML.from_document()
        |> LazyHTML.query("#site-sidebar a[aria-current=page]")

      unless path == "/blocks/app-shell",
        do: assert(LazyHTML.attribute(marked, "href") == [path])
    end
  end

  test "a component that is still to be built is in the sidebar and nowhere else" do
    entries = for {"Agent", entries} <- Catalog.sidebar(), entry <- entries, do: entry
    # The overview and 28 components.
    assert length(entries) == 29

    for %{ready: false} = entry <- entries do
      lede = entry.path |> page() |> LazyHTML.from_document() |> LazyHTML.query(".lede")
      assert LazyHTML.text(lede) == entry.summary
      refute entry in Catalog.all()
      refute entry in Catalog.search(entry.name)
    end
  end

  test "the look of the agent pages goes along to the next one" do
    {:ok, view, _} = live(build_conn(), "/components/thinking")
    refute has_element?(view, ".stage[data-lantern-theme]")
    view |> element("#look button", "Beautiful") |> render_click()

    {:ok, view, _} = live(build_conn(), "/components/thinking?look=beautiful")
    assert has_element?(view, ".stage[data-lantern-theme=beautiful]")
    assert has_element?(view, "#site-sidebar a[href='/components/text?look=beautiful']")
    assert has_element?(view, "#site-sidebar a[href='/components/button']")
  end

  test "the agent overview shows the conversation and the code that runs it, before the parts" do
    document = "/agent?look=beautiful" |> page() |> LazyHTML.from_document()
    find = &LazyHTML.query(document, &1)

    assert LazyHTML.attribute(find.("article section"), "id") == ~w(example code parts install)
    assert LazyHTML.attribute(find.("iframe"), "src") == ["/agent/chat?look=beautiful"]
    assert page("/agent/chat?look=beautiful") =~ ~s(<html lang="en" data-lantern-theme="beautiful">)
    refute page("/agent/chat?look=other") =~ "data-lantern-theme"

    for {id, file} <- [{"chat", "chat_live"}, {"assistant", "shop_assistant"}] do
      source = String.trim(File.read!("lib/lantern_demo_web/live/#{file}.ex"))
      assert LazyHTML.text(find.("#code-#{id}")) == source
    end

    assert length(LazyHTML.attribute(find.("#parts a"), "href")) == 28
    assert LazyHTML.attribute(find.("#site-sidebar a[aria-current=page]"), "href") == ["/agent?look=beautiful"]
    assert "/agent" in Enum.map(Catalog.search("ai conversation"), & &1.path)
  end

  test "a script plays its frames, and Replay starts it again" do
    {:ok, view, _} = live(build_conn(), "/components/loading-state")
    shows = fn label -> has_element?(view, "#drive [role=status]", label) end

    assert shows.("Reading 12 files")
    Process.sleep(3100)
    assert shows.("Comparing suppliers")

    view |> element("button[phx-value-example=drive]") |> render_click()
    Process.sleep(20)
    assert shows.("Reading 12 files")
  end

  test "the examples on the button page work" do
    {:ok, view, _} = live(build_conn(), "/components/button")
    view |> element("button[phx-click=bookmark]") |> render_click()
    assert has_element?(view, "button[phx-click=bookmark][aria-pressed=true]")
    view |> element("#save-form") |> render_submit()
    assert_push_event(view, "lantern:toast", %{})
  end

  test "shipping and refunding an order on the home page changes the numbers" do
    {:ok, view, html} = live(build_conn(), "/?order=1047")
    assert html =~ "$1,021"
    stats = fn -> view |> element("#orders .lui-stat-grid") |> render() end

    view |> element("#orders button", "Mark as shipped") |> render_click()
    refute has_element?(view, "#orders button", "Mark as shipped")
    assert stats.() =~ "$1,021"

    chart = view |> element("#orders-chart") |> render()
    view |> element("#orders-refund button[phx-click=refund]") |> render_click()
    assert stats.() =~ "$592"
    assert chart != view |> element("#orders-chart") |> render()
  end

  test "tickets move between the lists by drop and by button" do
    {:ok, view, _} = live(build_conn(), "/")
    list = fn key -> view |> element("#board-#{key}") |> render() end

    drop = %{"ids" => ["Export to CSV"], "from" => "next", "to" => "doing"}
    render_hook(view, "drop", Map.put(drop, "before_id", "Refund retries"))
    assert list.("doing") =~ ~r/Export to CSV.*Refund retries/s
    refute list.("next") =~ "Export to CSV"

    view |> element("button[phx-value-ticket='Export to CSV']") |> render_click()
    assert list.("done") =~ "Export to CSV"

    render_hook(view, "drop", %{drop | "ids" => ["not a ticket"]} |> Map.put("before_id", nil))
    refute render(view) =~ "not a ticket"
  end

  test "the index shows every component once, in one group" do
    tiles = page("/components") |> LazyHTML.from_document() |> LazyHTML.query(".tiles .still")

    assert Enum.sort(LazyHTML.attribute(tiles, "data-of")) ==
             Enum.sort(Enum.map(Catalog.all(), & &1.slug))

    for tile <- tiles, do: assert(tile |> LazyHTML.query("*") |> Enum.count() > 1)
    refute LazyHTML.to_html(tiles) =~ "phx-hook"
  end

  test "the sidebar marks the page and opens its group" do
    groups = fn path ->
      for group <-
            path
            |> page()
            |> LazyHTML.from_document()
            |> LazyHTML.query("#site-sidebar [data-expanded] .lui-nav-item-label"),
          do: group |> LazyHTML.text() |> String.trim()
    end

    assert groups.("/components") == []
    assert groups.("/components/button") == ["Actions"]

    marked =
      "/components/button"
      |> page()
      |> LazyHTML.from_document()
      |> LazyHTML.query("[aria-current=page]")

    assert LazyHTML.text(marked) =~ "Button"

    for path <- ["/", "/app/login"], do: refute(page(path) =~ "site-sidebar")
  end

  test "the site changes nothing about the theme Lantern ships" do
    refute File.read!("assets/css/site.css") =~ ~r/--lantern-[a-z-]+\s*:|@font-face|\.lui-/
  end

  # Only while mix.exs pins a commit. With a version from Hex the note goes away by itself.
  test "every page says that the site is ahead of Hex, and how to install what it shows" do
    paths = ["/", "/components", "/docs/foundations/colors", "/docs/getting-started/installation"]

    for path <- paths ++ Enum.map(Catalog.all(), & &1.path) do
      assert page(path) =~ "This site shows the next version", path
    end

    refute page("/livecode") =~ "This site shows the next version"
  end

  test "search opens the page it found" do
    {:ok, view, _} = live(build_conn(), "/")
    search = element(view, "#search")
    assert render_hook(search, "search", %{"query" => "drawer"}) =~ "slides in from an edge"
    render_hook(search, "open", %{"value" => "/components/button"})
    assert_redirect(view, "/components/button")
  end

  test "old addresses redirect" do
    for {old, new} <- [
          {"/docs", "/components"},
          {"/docs/forms", "/components"},
          {"/docs/forms/buttons", "/components/button"},
          {"/docs/getting-started/theming", "/docs/foundations/colors"},
          {"/docs/blocks", "/blocks/dashboard"},
          {"/docs/feedback/toasts", "/components/toast"},
          {"/docs/data-display/data-table", "/components/data-table"},
          {"/components/menu", "/components/dropdown"},
          {"/components/state-glyph", "/components/status-glyph"},
          {"/components/nope", "/components"}
        ] do
      assert build_conn() |> get(old) |> redirected_to(301) == new
    end

    # Every component that goes away leads to a page that exists.
    for name <- ~w(menu date-range-popover resource-list inspector price-grid scroll-area
                   state-glyph topology-svg matrix-table stage-strip area-chart bar-chart
                   line-chart sparkline progress-meter chat-kit) do
      "/components/" <> slug = build_conn() |> get("/components/#{name}") |> redirected_to(301)
      assert Catalog.get(slug), name
    end

    assert build_conn() |> get("/whats-new") |> redirected_to(301) =~ "CHANGELOG"
  end

  test "an address that never existed says so and leads on" do
    html = LanternDemoWeb.ErrorHTML.render("404.html", %{}) |> Phoenix.HTML.Safe.to_iodata() |> to_string()
    assert html =~ "This page does not exist"
    assert html =~ ~s(href="/components")
  end

  test "each kind of page gets its own styles" do
    refute page("/") =~ "legacy.css"
    assert page("/livecode") =~ "legacy.css"
  end

  test "pages load nothing from other hosts" do
    for path <- ["/", "/components", "/components/button", "/docs/foundations/colors"] do
      loaded =
        Regex.scan(~r/<(?:script|img|iframe|link)[^>]*(?:src|href)="([^"]+)"/, page(path),
          capture: :all_but_first
        )

      assert loaded != []
      for [url] <- loaded, do: assert(String.starts_with?(url, "/"), url)
    end
  end

  test "the install steps name the commit this site runs on" do
    {%{lantern_ui: {:git, _url, commit, _opts}}, _} = Code.eval_file("mix.lock")
    requirement = ~s({:lantern_ui, github: "go9/lantern-ui", ref: "#{commit}"})

    {:ok, _view, html} = live(build_conn(), "/docs/getting-started/installation")
    page = html |> LazyHTML.from_fragment() |> LazyHTML.query("article") |> LazyHTML.text()
    for code <- [requirement, "--format=esm --splitting", ~s(type="module")], do: assert(page =~ code)

    {:ok, _view, home} = live(build_conn(), "/")
    assert LazyHTML.text(LazyHTML.from_fragment(home)) =~ requirement


    written = for file <- Path.wildcard("lib/**/*.*ex"), File.read!(file) =~ ~r/{:lantern_ui, "~>/, do: file
    assert written == []
  end
end
