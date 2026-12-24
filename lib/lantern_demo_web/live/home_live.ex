defmodule LanternDemoWeb.HomeLive do
  use Phoenix.LiveView
  use LanternUI

  import LanternDemoWeb.Site.Code
  import LanternDemoWeb.Site.Shell

  alias LanternDemoWeb.Examples.{Orders, Previews}
  alias LanternDemoWeb.Site.{Catalog, Readme}

  @template Path.join(__DIR__, "../examples/orders.html.heex")
  @external_resource @template
  @source @template |> File.read!() |> LanternDemoWeb.Site.Example.format()

  @component Path.join(__DIR__, "../examples/orders.ex")
  @external_resource @component
  @component_source File.read!(@component)

  @board [
    {"next", "Next", ["Export to CSV", "Rate limits", "Invite by link"]},
    {"doing", "Doing", ["Refund retries", "New checkout page"]},
    {"done", "Done", ["Dark mode"]}
  ]

  def mount(_params, _session, socket),
    do:
      {:ok,
       assign(socket, source: @source, component: @component_source, board: @board, moved: nil)}

  def handle_params(params, _uri, socket), do: {:noreply, assign(socket, order: params["order"])}

  def handle_event("drop", %{"ids" => ids, "to" => to, "before_id" => before}, socket),
    do: {:noreply, update(socket, :board, &put_tickets(&1, ids, to, before))}

  def handle_event("move", %{"ticket" => ticket}, socket) do
    to = if ticket in elem(hd(socket.assigns.board), 2), do: "doing", else: "done"

    {:noreply,
     socket |> assign(moved: ticket) |> update(:board, &put_tickets(&1, [ticket], to, nil))}
  end

  defp put_tickets(board, ids, to, before) do
    ids = for {_, _, tickets} <- board, ticket <- tickets, ticket in ids, do: ticket

    for {key, title, tickets} <- board do
      {ahead, rest} = Enum.split_while(tickets, &(&1 != before))
      tickets = if key == to, do: (ahead -- ids) ++ ids ++ (rest -- ids), else: tickets -- ids
      {key, title, tickets}
    end
  end

  def render(assigns) do
    ~H"""
    <.landing>
      <section class="intro">
        <h1>Phoenix LiveView components for software people work in all day</h1>
        <div class="install">
          <code id="install">{Readme.requirement()}</code>
          <.copy id="install" />
          <.link href="/docs/getting-started/installation">Installation guide</.link>
        </div>
        <p>
          Works without Tailwind, draws charts on the server, and adds {Readme.kilobytes()} of compressed JavaScript to the first page of a new app.
        </p>
        <Readme.next_version />
      </section>

      <section class="show">
        <p>
          An orders page made of these components. Ship an order or refund one: the server updates the numbers and draws the chart again.
        </p>
        <.live_component module={Orders} id="orders" order={@order} />
        <details id="orders-source" phx-mounted={Phoenix.LiveView.JS.ignore_attributes("open")}>
          <summary>The template for this screen, {length(String.split(@source, "\n", trim: true))} lines, and its LiveComponent</summary>
          <.code id="orders-code" source={@source} />
          <.code id="orders-component" source={@component} language="elixir" />
        </details>
      </section>

      <section class="gallery" aria-labelledby="gallery">
        <h2 id="gallery">Drag a ticket, pick a day, open a question</h2>

        <.piece of="table" />
        <.piece of="calendar" />
        <.piece of="sortable"><Previews.preview of="sortable" board={@board} moved={@moved} /></.piece>
        <.piece of="timeline" />
        <.piece of="charts" />
        <div class="stack">
          <.piece of="alert" />
          <.piece of="progress" />
          <.piece of="message" />
        </div>
        <.piece of="accordion" />
        <.piece of="log-view" />

        <p><.link navigate="/components">See all {length(Catalog.all())} components</.link></p>
      </section>
    </.landing>
    """
  end

  attr :of, :string, required: true, doc: "Slug of the component."
  slot :inner_block, doc: "Shown instead of the small example."

  defp piece(assigns) do
    assigns = assign(assigns, :component, Catalog.get(assigns.of))

    ~H"""
    <article class="piece" data-of={@of}>
      <h3><.link {link_to(@component.path)}>{@component.name}</.link></h3>
      {render_slot(@inner_block) || Previews.preview(assigns)}
    </article>
    """
  end
end
