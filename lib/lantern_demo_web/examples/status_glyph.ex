defmodule LanternDemoWeb.Examples.StatusGlyph do
  @moduledoc false
  use LanternDemoWeb.Site.Example, stage: "row"

  example :list,
          "In a list",
          "One mark per row, so people can scan the column. This one changes when you press the button.",
          ~S"""
          <.status_glyph status={@status} /> Export times out
          <.button size="sm" phx-click="next">Next status</.button>
          """

  example :status, "Status", "Each status has its own shape, not only its own color.", ~S"""
  <span :for={status <- ~w(backlog todo in_progress done cancelled)} style="display: flex; flex-wrap: wrap; align-items: center; gap: 10px">
    <.status_glyph status={status} /> {status}
  </span>
  """

  example :neutral,
          "Without color",
          "In a long table a column of colors is loud. The shape says it too.",
          ~S"""
          <span :for={status <- ~w(todo in_progress done)} style="display: flex; flex-wrap: wrap; align-items: center; gap: 10px">
            <.status_glyph status={status} muted /> {status}
          </span>
          """

  example :priority, "Priority", "Bars that fill up.", ~S"""
  <span :for={priority <- ~w(none low medium high urgent)} style="display: flex; flex-wrap: wrap; align-items: center; gap: 10px">
    <.priority_glyph priority={priority} /> {priority}
  </span>
  """

  @accessibility ["A screen reader skips the mark, so write the word next to it, or set label."]
  @statuses ~w(todo in_progress done)

  def init(socket), do: assign(socket, status: "todo")

  def handle_event("next", _params, socket) do
    [_, next | _] = Enum.drop_while(@statuses ++ ["todo"], &(&1 != socket.assigns.status))
    {:noreply, assign(socket, status: next)}
  end
end
