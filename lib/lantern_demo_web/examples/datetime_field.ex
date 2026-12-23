defmodule LanternDemoWeb.Examples.DatetimeField do
  @moduledoc false
  use LanternDemoWeb.Site.Example, stage: "narrow"

  example :date, "Date", "Type the numbers. The field moves to the next part by itself.", ~S"""
  <form id="start-form" phx-submit="start">
    <.stack gap="sm">
      <.datetime_field id="start" name="start" mode={:date} value={@start} aria-label="First day" />
      <div><.button type="submit" size="sm">Save</.button></div>
    </.stack>
  </form>
  <p>{if @start == "", do: "No date yet.", else: "First day: #{@start}"}</p>
  """

  example :time, "Time", "Set the precision to seconds when they matter.", ~S"""
  <.datetime_field
    id="ran-for"
    name="ran_for"
    mode={:time}
    precision={:second}
    value="00:12:30"
    aria-label="Run time"
  />
  """

  example :datetime,
          "Date and time",
          "Without a calendar. Use the date picker when people need to see the week.",
          ~S"""
          <.datetime_field
            id="logged-at"
            name="logged_at"
            mode={:datetime}
            value="2026-12-24T08:45"
            aria-label="Logged at"
          />
          """

  @keyboard [
    {["↑"], "Raise the marked part."},
    {["↓"], "Lower the marked part."},
    {["→"], "Go to the next part."},
    {["Backspace"], "Clear the marked part."}
  ]

  def init(socket), do: assign(socket, start: "2027-01-04")

  def handle_event("start", %{"start" => start}, socket),
    do: {:noreply, assign(socket, start: start)}
end
