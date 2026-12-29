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

  example :job,
          "Work that runs by itself",
          "Moving means it works. Standing still with a dot means it waits for a person.",
          ~S"""
          <.status_glyph status={@job} size="lg" /> {@words[@job]}
          <.button size="sm" phx-click="next_job">Next</.button>
          """

  example :status, "Status", "Each status has its own shape, not only its own color.", ~S"""
  <span :for={status <- ~w(backlog todo in_progress working waiting done failed cancelled skipped)} style="display: flex; flex-wrap: wrap; align-items: center; gap: 10px">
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

  example :claimed,
          "Checked or only said",
          "With claimed the mark is open and dashed, never green. result_list puts words beside it.",
          ~S"""
          <span style="display: flex; align-items: center; gap: 10px"><.status_glyph status="done" label="Checked" /> We counted 12 boxes</span>
          <span style="display: flex; align-items: center; gap: 10px"><.status_glyph status="done" claimed label="Said" /> The driver says 12 boxes</span>
          """

  example :priority, "Priority", "Bars that fill up.", ~S"""
  <span :for={priority <- ~w(none low medium high urgent)} style="display: flex; flex-wrap: wrap; align-items: center; gap: 10px">
    <.priority_glyph priority={priority} /> {priority}
  </span>
  """

  @accessibility ["A screen reader skips the mark, so write the word next to it, or set label."]
  @statuses ~w(todo in_progress done)
  @jobs ~w(todo working waiting done failed)
  @words %{
    "todo" => "Not started",
    "working" => "Runs the tests",
    "waiting" => "Asks which branch to use",
    "done" => "Tests passed",
    "failed" => "Tests failed"
  }

  def init(socket), do: assign(socket, status: "todo", job: "working", words: @words)

  def handle_event("next", _params, socket) do
    {:noreply, assign(socket, status: after_this(@statuses, socket.assigns.status))}
  end

  def handle_event("next_job", _params, socket) do
    {:noreply, assign(socket, job: after_this(@jobs, socket.assigns.job))}
  end

  defp after_this(all, now) do
    [_, next | _] = Enum.drop_while(all ++ all, &(&1 != now))
    next
  end
end
