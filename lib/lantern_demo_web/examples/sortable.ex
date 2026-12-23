defmodule LanternDemoWeb.Examples.Sortable do
  @moduledoc false
  use LanternDemoWeb.Site.Example

  example :board,
          "Between lists",
          "Drag a ticket, or focus it and press Alt with an arrow. Done takes only from Doing. A third ticket in Doing goes back.",
          ~S"""
          <div class="board">
            <section :for={{key, title, tickets} <- @board} aria-label={title}>
              <h3>{title}</h3>
              <.sortable
                id={"board-#{key}"}
                key={key}
                group="board"
                aria-label={title}
                accepts={if key == "done", do: ["doing"]}
                on_drop="drop"
                reorder
              >
                <ul>
                  <li
                    :for={ticket <- tickets}
                    id={"ticket-#{:erlang.phash2(ticket)}"}
                    data-part="item"
                    data-id={ticket}
                    draggable="true"
                    tabindex="0"
                  >
                    {ticket}
                    <.button
                      :if={key == "doing"}
                      size="icon-xs"
                      variant="ghost"
                      label={"Move #{ticket} to Done"}
                      phx-click="finish"
                      phx-value-ticket={ticket}
                    >
                      <.icon name="arrow-right" />
                    </.button>
                  </li>
                </ul>
              </.sortable>
            </section>
          </div>
          """

  example :order, "In one list", "Set reorder to drop between items.", ~S"""
  <div class="board">
    <.sortable id="steps" key="steps" group="steps" aria-label="Steps" on_drop="sort-steps" reorder>
      <ol>
        <li
          :for={step <- @steps}
          id={"step-#{step}"}
          data-part="item"
          data-id={step}
          draggable="true"
          tabindex="0"
        >
          {step}
        </li>
      </ol>
    </.sortable>
  </div>
  <p>The server has: {Enum.join(@steps, ", ")}</p>
  """

  example :zone,
          "Drop area",
          "Without reorder, a drop always adds to the end. The drop area says so.",
          ~S"""
          <div class="board">
            <.sortable id="unread" key="unread" group="mail" aria-label="Unread" on_drop="archive">
              <ul>
                <li
                  :for={mail <- @mail}
                  id={"mail-#{mail}"}
                  data-part="item"
                  data-id={mail}
                  draggable="true"
                  tabindex="0"
                >
                  {mail}
                </li>
              </ul>
            </.sortable>
            <.sortable id="archive" key="archive" group="mail" aria-label="Archive" on_drop="archive">
              <.drop_zone variant="target">Drop here to archive ({3 - length(@mail)})</.drop_zone>
            </.sortable>
          </div>
          """

  example :cards,
          "As cards",
          "A grip, a place, controls, and buttons for people who cannot drag. What is locked stays.",
          ~S"""
          <.sortable id="checks" key="checks" group="checks" aria-label="Checks" on_drop="sort-checks" reorder>
            <.stack gap="sm">
              <.sortable_item id="check-start" value="start" label="Start" locked>
                <strong>Start</strong>
                <p>Always the first.</p>
              </.sortable_item>
              <.sortable_item
                :for={{check, n} <- Enum.with_index(@checks, 1)}
                id={"check-#{check}"}
                value={check}
                position={n}
                label={check}
              >
                <strong>{check}</strong>
                <p>Runs on every order.</p>
                <:actions><.switch id={"on-#{check}"} name={check} checked aria-label={check} /></:actions>
                <:footer>
                  <.badge size="sm">Draft</.badge>
                  <.move_buttons label={check} />
                </:footer>
              </.sortable_item>
            </.stack>
          </.sortable>
          """

  @keyboard [
    {["Tab"], "Move to an item."},
    {["Alt", "↑"], "Move it up in a reorder list."},
    {["Alt", "↓"], "Move it down in a reorder list."},
    {["Alt", "←"], "Send it to the previous list."},
    {["Alt", "→"], "Send it to the next list."}
  ]

  @accessibility [
    "Give every item tabindex=\"0\", so it can be moved without a pointer.",
    "Name every list with aria-label. After a move, screen readers hear the item, the list and its place.",
    "On a touch screen, hold an item for a moment and then drag it."
  ]

  def init(socket) do
    assign(socket,
      board: [
        {"next", "Next", ["Export to CSV", "Rate limits"]},
        {"doing", "Doing", ["Refund retries"]},
        {"done", "Done", ["Dark mode"]}
      ],
      steps: ~w(Build Test Release),
      checks: ~w(Address Payment Stock),
      mail: ~w(Invoice Welcome Digest)
    )
  end

  def handle_event("drop", %{"ids" => ids, "to" => to, "before_id" => before}, socket) do
    board = move(socket.assigns.board, ids, to, before)

    # The card has already moved in the browser. Without a change here it goes back.
    if allowed?(socket.assigns.board, board),
      do: {:noreply, assign(socket, board: board)},
      else: {:noreply, socket}
  end

  def handle_event("finish", %{"ticket" => ticket}, socket),
    do: {:noreply, update(socket, :board, &move(&1, [ticket], "done", nil))}

  def handle_event("sort-steps", %{"ids" => ids, "before_id" => before}, socket),
    do: {:noreply, update(socket, :steps, &put(&1, known(&1, ids), before))}

  def handle_event("sort-checks", %{"ids" => ids, "before_id" => before}, socket),
    do: {:noreply, update(socket, :checks, &put(&1, known(&1, ids), before))}

  def handle_event("archive", %{"ids" => ids, "to" => "archive"}, socket),
    do: {:noreply, update(socket, :mail, &(&1 -- ids))}

  def handle_event("archive", _params, socket), do: {:noreply, socket}

  @doc "Moves tickets of a board to the list `to`, in front of `before` or at the end."
  def move(board, ids, to, before) do
    ids = board |> Enum.flat_map(&elem(&1, 2)) |> known(ids)

    for {key, title, tickets} <- board,
        do: {key, title, if(key == to, do: put(tickets, ids, before), else: tickets -- ids)}
  end

  # Checked here too: Doing holds two, and Done takes only what was in Doing.
  defp allowed?(old, new) do
    length(tickets(new, "doing")) <= 2 and
      tickets(new, "done") -- (tickets(old, "done") ++ tickets(old, "doing")) == []
  end

  defp tickets(board, key), do: Enum.find_value(board, fn {k, _, list} -> k == key && list end)

  # The ids come from the browser.
  defp known(items, ids), do: Enum.filter(items, &(&1 in ids))

  defp put(items, ids, before) do
    {ahead, rest} = Enum.split_while(items, &(&1 != before))
    (ahead -- ids) ++ ids ++ (rest -- ids)
  end
end
