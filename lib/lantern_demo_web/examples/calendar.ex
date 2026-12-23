defmodule LanternDemoWeb.Examples.Calendar do
  @moduledoc false
  use LanternDemoWeb.Site.Example

  example :pick,
          "Pick a day",
          "The browser keeps the choice and fires lantern:change. To send a day with a form, use the date picker.",
          ~S"""
          <.calendar id="delivery" month={~D[2026-12-01]} selected={~D[2026-12-24]} week_start={1} />
          """

  example :limits, "Limits", "Days outside min and max cannot be chosen.", ~S"""
  <.calendar
    id="next-two-weeks"
    month={~D[2026-12-01]}
    min="2026-12-07"
    max="2026-12-20"
    week_start={1}
  />
  """

  example :week, "First day of the week", "0 is Sunday, 1 is Monday.", ~S"""
  <.calendar id="from-sunday" month={~D[2026-12-01]} selected={~D[2026-12-24]} week_start={0} />
  """

  @keyboard [
    {["→"], "Next day."},
    {["↓"], "Same day next week."},
    {["PageDown"], "Next month."},
    {["Enter"], "Choose the day."}
  ]
end
