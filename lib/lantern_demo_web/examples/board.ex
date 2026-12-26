defmodule LanternDemoWeb.Examples.Board do
  @moduledoc false
  use LanternDemoWeb.Site.Example

  example :reports,
          "Only some columns take a card",
          "Drag a card from Review, or focus it and press a or c. Closed is a strip that takes cards too.",
          ~S"""
          <.board
            :let={b}
            id="reports"
            label="Reports"
            on_drop="move"
            start="review"
            style="height: 26rem"
          >
            <.board_column
              :for={{key, title, cards} <- @reports}
              board={b}
              key={key}
              title={title}
              count={length(cards)}
              accepts={if key in ~w(accepted closed), do: ["review"], else: []}
              shortcut={%{"accepted" => "a", "closed" => "c"}[key]}
              open={key != "closed" or @closed?}
              on_collapse={key == "closed" && "fold"}
              empty="Nothing here"
            >
              <.board_card
                :for={card <- cards}
                id={"report-#{card.id}"}
                value={card.id}
                on_click="open"
                locked={key != "review"}
                color={if card.kind == "Bug", do: "danger", else: "neutral"}
                fresh={card.id == @moved}
              >
                <:header><.badge size="sm">{card.kind}</.badge><span>{card.age}</span></:header>
                {card.title}
                <:footer>
                  {card.by}
                  <.button :if={key == "accepted"} size="xs" phx-click="start" phx-value-id={card.id}>
                    Start
                  </.button>
                </:footer>
              </.board_card>
            </.board_column>
          </.board>
          <p>{@said}</p>
          """

  example :order,
          "Cards with a place",
          "With reorder people drop between cards. The server refuses a third card in Packing, and it goes back.",
          ~S"""
          <.board :let={b} id="orders" label="Orders" on_drop="sort" reorder>
            <.board_column
              :for={{key, title, orders} <- @orders}
              board={b}
              key={key}
              title={title}
              count={length(orders)}
              empty="Empty"
            >
              <.board_card :for={order <- orders} id={"order-#{:erlang.phash2(order)}"} value={order}>
                {order}
              </.board_card>
            </.board_column>
          </.board>
          """

  example :flush,
          "Without frames",
          "For a board that is the page, or another view of a table.",
          ~S"""
          <.board :let={b} id="visits" label="Visits" on_drop="jobs" flush>
            <.board_column board={b} key="planned" title="Planned" count={2}>
              <.board_card id="visit-1" value={1}>Shop in Turin<:footer>Monday</:footer></.board_card>
              <.board_card id="visit-2" value={2}>Shop in Lyon<:footer>Tuesday</:footer></.board_card>
            </.board_column>
            <.board_column board={b} key="done" title="Done" empty="No visit yet" />
          </.board>
          """

  example :busy,
          "Waiting",
          "A busy card waits for something and stays. A glyph and a button fit in the heading.",
          ~S"""
          <.board :let={b} id="jobs" label="Jobs" on_drop="jobs">
            <.board_column board={b} key="open" title="Open" count="90+" accepts={[]}>
              <:leading><.status_glyph status="todo" /></:leading>
              <:actions>
                <.button size="icon-xs" variant="ghost" label="New job"><.icon name="plus" /></.button>
              </:actions>
              <.board_card id="job-1" value={1} busy>
                Count the shelves
                <:footer>Asking the store…</:footer>
              </.board_card>
              <:footer>Newest 1 of 90+</:footer>
            </.board_column>
            <.board_column board={b} key="done" title="Done" accepts={[]} empty="Nothing done yet" />
          </.board>
          """

  example :loading,
          "While it loads",
          "With loading, a column keeps the place of its cards, so nothing jumps when they come.",
          ~S"""
          <.board :let={b} id="slow" label="Reports" on_drop="move">
            <.board_column
              :for={{key, title, cards} <- Enum.take(@reports, 2)}
              board={b}
              key={key}
              title={title}
              count={length(cards)}
              loading={@loading && length(cards)}
              accepts={[]}
            >
              <.board_card :for={card <- cards} id={"slow-#{card.id}"} value={card.id} locked>
                <:header><.badge size="sm">{card.kind}</.badge><span>{card.age}</span></:header>
                {card.title}
                <:footer>{card.by}</:footer>
              </.board_card>
            </.board_column>
          </.board>
          <p><.button size="sm" phx-click="load" disabled={@loading}>Load again</.button></p>
          """

  @keyboard [
    {["↑", "↓", "←", "→"], "Go from card to card."},
    {["Enter"], "Open the card."},
    {["Alt", "→"], "Send the card to the next column that takes it."},
    {["Alt", "↓"], "Move it down, on a board with reorder."}
  ]
  @accessibility [
    "After a move, screen readers hear the card, the column and its place.",
    "A color at the edge of a card says nothing by itself: write the word on the card."
  ]

  def init(socket) do
    assign(socket,
      closed?: false,
      loading: false,
      moved: nil,
      said: "Press a card to open it.",
      reports: [
        {"new", "New", [%{id: 1, kind: "Idea", title: "A darker theme", by: "Ada", age: "4m"}]},
        {"review", "Review",
         [
           %{id: 2, kind: "Bug", title: "Nothing happens on Save", by: "Tom", age: "2h"},
           %{id: 3, kind: "Idea", title: "Print two labels on one sheet", by: "Ada", age: "1d"}
         ]},
        {"accepted", "Accepted", []},
        {"closed", "Closed", [%{id: 4, kind: "Idea", title: "Fax", by: "Kim", age: "9d"}]}
      ],
      orders: [
        {"next", "Next", ["Tape", "Labels", "Shelf"]},
        {"packing", "Packing", ["Boxes"]},
        {"sent", "Sent", []}
      ]
    )
  end

  def handle_event("load", _params, socket) do
    Process.send_after(self(), "loaded", 1500)
    {:noreply, assign(socket, loading: true)}
  end

  def handle_event("loaded", _params, socket), do: {:noreply, assign(socket, loading: false)}

  # Every move comes from the browser, so it is checked here too.
  def handle_event("move", %{"ids" => [id], "from" => "review", "to" => to}, socket)
      when to in ~w(accepted closed) do
    reports = socket.assigns.reports
    {"review", _, waiting} = List.keyfind(reports, "review", 0)

    case Enum.find(waiting, &(to_string(&1.id) == id)) do
      nil ->
        {:noreply, socket}

      card ->
        reports =
          for {key, title, cards} <- reports do
            cards = List.delete(cards, card)
            {key, title, if(key == to, do: [card | cards], else: cards)}
          end

        {:noreply, assign(socket, reports: reports, moved: card.id)}
    end
  end

  def handle_event("move", _params, socket), do: {:noreply, socket}
  def handle_event("jobs", _params, socket), do: {:noreply, socket}
  def handle_event("fold", _params, socket), do: {:noreply, update(socket, :closed?, &(!&1))}

  def handle_event("open", %{"id" => id}, socket),
    do: {:noreply, assign(socket, said: "Opened report #{id}.")}

  def handle_event("start", %{"id" => id}, socket),
    do: {:noreply, assign(socket, said: "Started report #{id}.")}

  def handle_event("sort", %{"ids" => ids, "to" => to, "before_id" => before}, socket) do
    orders = move(socket.assigns.orders, ids, to, before)
    {_, _, packing} = List.keyfind(orders, "packing", 0)
    {:noreply, if(length(packing) > 2, do: socket, else: assign(socket, orders: orders))}
  end

  # Puts them in the column `to`, in front of `before` or at the end.
  defp move(board, ids, to, before) do
    for {key, title, items} <- board do
      {ahead, rest} = Enum.split_while(items -- ids, &(&1 != before))
      {key, title, if(key == to, do: ahead ++ ids ++ rest, else: items -- ids)}
    end
  end
end
