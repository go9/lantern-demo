defmodule LanternDemoWeb.Examples.DatetimeField do
  @moduledoc false
  use LanternDemoWeb.Site.Example, stage: "narrow"

  example :date,
          "Date",
          "Type the digits. The next part gets the focus by itself.",
          ~S"""
          <form id="start-form" phx-change="start">
            <.datetime_field id="start" name="start" value={@start} aria-label="First day" />
          </form>
          <p>{if @start == "", do: "No date yet.", else: "The server has #{@start}."}</p>
          """

  example :datetime,
          "Date and time",
          "Without a calendar. Use the date picker when people need to see the week.",
          ~S"""
          <.datetime_field
            id="logged-at"
            name="logged_at"
            mode="datetime"
            value={~N[2026-12-24 08:45:00]}
            aria-label="Logged at"
          />
          """

  example :time, "Time", "Show seconds or milliseconds when they matter.", ~S"""
  <.datetime_field
    id="finish"
    name="finish"
    mode="time"
    precision="millisecond"
    value={~T[14:03:27.518]}
    aria-label="Finish time"
  />
  """

  example :format,
          "Another order, 24 hours",
          "Set it once for the whole app in its config, or for one field with format.",
          ~S"""
          <.datetime_field
            id="departs"
            name="departs"
            mode="datetime"
            format="dd.mm.yyyy 24h"
            value={~N[2026-12-24 14:30:00]}
            aria-label="Departs at"
          />
          """

  @keyboard [
    {["Tab"], "Go to the field, and out of it again."},
    {["←", "→"], "Go to the previous or next part."},
    {["↑", "↓"], "Raise or lower the part."},
    {["Home", "End"], "Smallest or largest value of the part."},
    {["⌘", "V"], "Paste a whole date, such as 2027-03-15."},
    {["Backspace"], "Empty the part, then go to the one before it."}
  ]

  @accessibility [
    "A screen reader reads the parts as one group. Name it with aria-label.",
    "The parts are real inputs, so phones show a number keyboard."
  ]

  def init(socket), do: assign(socket, start: "2027-01-04")

  def handle_event("start", %{"start" => start}, socket),
    do: {:noreply, assign(socket, start: start)}
end
