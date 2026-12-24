defmodule LanternDemoWeb.Examples.Calendar do
  @moduledoc false
  use LanternDemoWeb.Site.Example

  example :pick, "Pick a day", "The server hears which day was picked.", ~S"""
  <.calendar id="delivery" selected={@day} on_change="pick-day" />
  <p>Delivery on {Calendar.strftime(@day, "%A, %B %-d")}.</p>
  """

  example :limits,
          "Limits",
          "Only the days, months and years between min and max can be picked.",
          ~S"""
          <.calendar
            id="sprint"
            min={~D[2026-12-07]}
            max={~D[2026-12-18]}
            month={~D[2026-12-01]}
            on_change="pick-sprint-day"
          />
          """

  example :week, "Start on Monday", "Sunday is 0, Monday is 1.", ~S"""
  <.calendar id="from-monday" month={~D[2026-12-01]} week_start={1} on_change="pick-from-monday" />
  """

  @keyboard [
    {["Tab"],
     "Go through the arrows and lists above, then to the picked day. The other days are not tab stops."},
    {["←", "→"], "Previous or next day."},
    {["↑", "↓"], "Same day of the previous or next week."},
    {["Home", "End"], "First or last day of the week."},
    {["PageUp", "PageDown"], "Previous or next month. With Shift: year."},
    {["Enter"], "Pick the day. Space does the same."}
  ]

  @accessibility [
    "It is a grid: a screen reader reads the full date and says which day is picked, and which is today.",
    "A new month is announced."
  ]

  def init(socket), do: assign(socket, day: ~D[2026-12-24])

  def handle_event("pick-day", %{"value" => day}, socket),
    do: {:noreply, assign(socket, day: Date.from_iso8601!(day))}
end
