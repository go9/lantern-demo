defmodule LanternDemoWeb.ComponentsLive do
  @moduledoc "The index at `/components` and the page of one component at `/components/:slug`."
  use Phoenix.LiveView
  use LanternUI

  import LanternDemoWeb.Site.Code
  import LanternDemoWeb.Site.Shell

  alias LanternDemoWeb.Examples.Previews
  alias LanternDemoWeb.Site.{Catalog, Example, Needs}
  alias Phoenix.LiveView.JS

  # Examples that need two columns of the index. Together they fill every row of six.
  @wide ~w(input textarea slider date-picker data-table table sortable
           charts stat timeline log-view alert toast empty-state skeleton
           diff-viewer settings split-pane
           modal alert-dialog sheet command file-upload popover tooltip app-shell accordion)

  def mount(_params, _session, socket), do: {:ok, socket}

  def handle_params(%{"slug" => slug} = params, _uri, socket) do
    case Catalog.get(slug) do
      nil ->
        {:noreply, push_navigate(socket, to: "/components")}

      %{ready: false} = component ->
        {:noreply,
         assign(socket, component: component, page_title: "#{component.name} · Lantern")}

      component ->
        look = if component.purpose == "Agent" and params["look"] == "beautiful", do: "beautiful"
        socket = socket |> assign(look: look) |> show(component)
        {:noreply, component.examples.params(params, socket)}
    end
  end

  def handle_params(_params, _uri, socket),
    do: {:noreply, assign(socket, component: nil, page_title: "Components · Lantern")}

  # A patch stays on the same page and keeps the state of its examples.
  defp show(%{assigns: %{component: component}} = socket, component), do: socket

  defp show(socket, component) do
    needs =
      Map.new(component.examples.examples(), &{&1.name, Needs.of(component.examples, &1.name)})

    socket
    |> assign(component: component, needs: needs, page_title: "#{component.name} · Lantern")
    |> component.examples.init()
    |> Example.run(component.examples)
  end

  # Events come from the examples, so the examples module answers them.
  def handle_event(event, params, socket),
    do: socket.assigns.component.examples.handle_event(event, params, socket)

  # An example sends itself an event with Process.send_after/3.
  def handle_info(event, socket) when is_binary(event), do: handle_event(event, %{}, socket)

  def render(%{component: nil} = assigns) do
    assigns = assign(assigns, wide: @wide)

    ~H"""
    <.shell current="/components">
      <div class="index">
        <h1>Components</h1>
        <p class="lede">See them work together in <.link href="/app">a small ticket app</.link>, or in <.link navigate="/looks/projects">one app in three looks</.link>.</p>
        <section :for={{purpose, components} <- Catalog.purposes()}>
          <h2>{purpose}</h2>
          <p :if={purpose == "Agent"}>See them work together in <.link navigate="/agent">one conversation</.link>.</p>
          <ul class="tiles">
            <li :for={c <- components} class={(c.slug in @wide or purpose == "Agent") && "wide"}>
              <.link {link_to(c.path)}>{c.name}</.link>
              <p>{c.summary}</p>
              <div class="still" data-of={c.slug} inert>{Previews.still(c.slug)}</div>
            </li>
          </ul>
        </section>
        <section :for={{group, pages} <- Catalog.groups()}>
          <h2>{group}</h2>
          <ul class="pages">
            <li :for={page <- pages}>
              <.link {link_to(page.path)}>{page.name}</.link>
              <span>{page.summary}</span>
            </li>
          </ul>
        </section>
      </div>
    </.shell>
    """
  end

  def render(%{component: %{ready: false}} = assigns) do
    ~H"""
    <.shell current={@component.path}>
      <article class="component">
        <h1>{@component.name}</h1>
        <p class="lede">{@component.summary}</p>
      </article>
    </.shell>
    """
  end

  def render(assigns) do
    ~H"""
    <.shell current={@component.path} look={@look}>
      <article class="component">
        <h1>{@component.name}</h1>
        <p class="lede">{@component.summary}</p>
        <.tabs_list
          :if={@component.purpose == "Agent"}
          id="look"
          class="look"
          role="radiogroup"
          aria-label="Look"
          active_tab={@look || "lantern"}
        >
          <:tab name="lantern" phx-click={JS.patch(@component.path)}>Lantern</:tab>
          <:tab name="beautiful" phx-click={JS.patch("#{@component.path}?look=beautiful")}>Beautiful</:tab>
        </.tabs_list>

        <section :for={example <- @component.examples.examples()} id={"example-#{example.name}"}>
          <h2>{example.title}</h2>
          <p>{example.about}</p>
          <div class="example">
            <iframe
              :if={example.name in @component.examples.framed() and shown?(example.name, assigns)}
              src={"/preview/#{@component.slug}/#{example.name}#{@look && "?look=#{@look}"}"}
              title={example.title}
              loading="lazy"
            />
            <div
              :if={example.name not in @component.examples.framed()}
              class={["stage", @component.examples.stage(), @component.purpose == "Agent" && "agent", example.name in @component.examples.scripts() && "scripted"]}
              data-lantern-theme={@look}
            >
              {if shown?(example.name, assigns), do: @component.examples.example(example.name, assigns)}
            </div>
            <.button
              :if={example.name in @component.examples.scripts()}
              class="replay"
              size="sm"
              variant="ghost"
              phx-click="replay"
              phx-value-example={example.name}
            >
              Replay
            </.button>
            <.code id={"code-#{example.name}"} source={example.source} />
            <details
              :if={needs = @needs[example.name]}
              id={"needs-of-#{example.name}"}
              class="needs"
              phx-mounted={JS.ignore_attributes("open")}
            >
              <summary>
                {if needs.assigns == [] and needs.events == [],
                  do: "It also needs this line",
                  else: "Your LiveView also needs"}
                <code :for={name <- needs.assigns}>@{name}</code>
                <code :for={event <- needs.events}>"{event}"</code>
              </summary>
              <.code id={"needs-#{example.name}"} source={needs.code} language="elixir" />
            </details>
          </div>
        </section>

        <section id="attributes">
          <h2>Attributes</h2>
          <.api :for={{name, spec} <- Catalog.functions(@component)} name={name} spec={spec} />
        </section>

        <section :if={@component.examples.keyboard() != []} id="keyboard">
          <h2>Keyboard</h2>
          <dl class="keys">
            <div :for={{keys, does} <- @component.examples.keyboard()}>
              <dt><.kbd keys={keys} size="sm" /></dt>
              <dd>{does}</dd>
            </div>
          </dl>
        </section>

        <section :if={@component.examples.accessibility() != []} id="accessibility">
          <h2>Accessibility</h2>
          <ul>
            <li :for={note <- @component.examples.accessibility()}>{note}</li>
          </ul>
        </section>

        <p><.link href={source_url(@component)}>Source on GitHub</.link></p>
      </article>
      <.toast_group :if={@component.slug != "toast"} id="toasts" />
    </.shell>
    """
  end

  # A script takes its example away for a moment to start again.
  defp shown?(name, assigns),
    do: name not in assigns.component.examples.scripts() or assigns[name] != nil

  attr :name, :atom, required: true
  attr :spec, :map, required: true

  defp api(assigns) do
    ~H"""
    <h3><code>&lt;.{@name}&gt;</code></h3>
    <.table tabindex="0" role="region" aria-label={"Attributes of #{@name}"}>
      <.table_head>
        <:col>Name</:col>
        <:col>Type</:col>
        <:col>Default</:col>
        <:col>What it does</:col>
      </.table_head>
      <.table_body>
        <.table_row :for={attr <- @spec.attrs}>
          <:cell><code>{attr.name}</code></:cell>
          <:cell><code>{type(attr)}</code></:cell>
          <:cell><code>{default(attr)}</code></:cell>
          <:cell><.doc text={attr.doc} /></:cell>
        </.table_row>
        <.table_row :for={slot <- @spec.slots}>
          <:cell><code>:{slot.name}</code></:cell>
          <:cell>slot</:cell>
          <:cell>{slot.required && "required"}</:cell>
          <:cell><.doc text={slot.doc} /></:cell>
        </.table_row>
      </.table_body>
    </.table>
    """
  end

  # Attribute docs are Markdown, and backticks are all they use.
  defp doc(assigns) do
    ~H"""
    <%= for {part, i} <- Enum.with_index(String.split(@text || "", "`")) do %><code :if={rem(i, 2) == 1}>{part}</code>{if rem(i, 2) == 0, do: part}<% end %>
    """
  end

  defp type(%{opts: opts, type: type}) do
    case opts[:values] do
      nil -> inspect(type)
      values -> Enum.map_join(values, " ", &to_string/1)
    end
  end

  defp default(%{required: true}), do: "required"
  defp default(%{type: :global}), do: ""

  defp default(%{opts: opts}),
    do: if(Keyword.has_key?(opts, :default), do: inspect(opts[:default]), else: "")

  defp source_url(%{module: module}) do
    file =
      module.module_info(:compile)[:source]
      |> to_string()
      |> String.split("/lantern_ui/lib/")
      |> List.last()

    "https://github.com/go9/lantern-ui/blob/main/lib/#{file}"
  end
end
