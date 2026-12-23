defmodule LanternDemoWeb.Examples.Sortable do
  @moduledoc false
  use LanternDemoWeb.Site.Example

  example :board,
          "Between lists",
          "Drag a ticket. The hook reports the drop and the server moves it. The arrow does the same by keyboard and touch.",
          ~S"""
          <div class="board">
            <section :for={{key, title, tickets} <- @board} aria-label={title}>
              <h3>{title}</h3>
              <.sortable id={"board-#{key}"} key={key} group="board" event="drop" reorder>
                <ul>
                  <li
                    :for={ticket <- tickets}
                    id={"ticket-#{:erlang.phash2(ticket)}"}
                    data-part="item"
                    data-id={ticket}
                    draggable="true"
                  >
                    {ticket}
                    <.button
                      :if={key != "done"}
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
    <.sortable id="steps" key="steps" group="steps" event="sort-steps" reorder>
      <ol>
        <li
          :for={step <- @steps}
          id={"step-#{step}"}
          data-part="item"
          data-id={step}
          draggable="true"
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
            <.sortable id="unread" key="unread" group="mail" event="archive">
              <ul>
                <li
                  :for={mail <- @mail}
                  id={"mail-#{mail}"}
                  data-part="item"
                  data-id={mail}
                  draggable="true"
                >
                  {mail}
                </li>
              </ul>
            </.sortable>
            <.sortable id="archive" key="archive" group="mail" event="archive">
              <.drop_zone variant="target">Drop here to archive ({3 - length(@mail)})</.drop_zone>
            </.sortable>
          </div>
          """

  @accessibility [
    "Dragging needs a pointer. Always give another way, such as the arrow button in the first example."
  ]

  def init(socket) do
    assign(socket,
      board: [
        {"next", "Next", ["Export to CSV", "Rate limits"]},
        {"doing", "Doing", ["Refund retries"]},
        {"done", "Done", ["Dark mode"]}
      ],
      steps: ~w(Build Test Release),
      mail: ~w(Invoice Welcome Digest)
    )
  end

  def handle_event("drop", %{"ids" => ids, "to" => to, "before_id" => before}, socket),
    do: {:noreply, update(socket, :board, &move(&1, ids, to, before))}

  def handle_event("finish", %{"ticket" => ticket}, socket),
    do: {:noreply, update(socket, :board, &move(&1, [ticket], "done", nil))}

  def handle_event("sort-steps", %{"ids" => ids, "before_id" => before}, socket),
    do: {:noreply, update(socket, :steps, &put(&1, known(&1, ids), before))}

  def handle_event("archive", %{"ids" => ids, "to" => "archive"}, socket),
    do: {:noreply, update(socket, :mail, &(&1 -- ids))}

  def handle_event("archive", _params, socket), do: {:noreply, socket}

  @doc "Moves tickets of a board to the list `to`, in front of `before` or at the end."
  def move(board, ids, to, before) do
    ids = board |> Enum.flat_map(&elem(&1, 2)) |> known(ids)

    for {key, title, tickets} <- board,
        do: {key, title, if(key == to, do: put(tickets, ids, before), else: tickets -- ids)}
  end

  # The ids come from the browser.
  defp known(items, ids), do: Enum.filter(items, &(&1 in ids))

  defp put(items, ids, before) do
    {ahead, rest} = Enum.split_while(items, &(&1 != before))
    (ahead -- ids) ++ ids ++ (rest -- ids)
  end
end
