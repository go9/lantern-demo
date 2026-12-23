defmodule LanternDemoWeb.Examples.Calendar do
  @moduledoc false
  use LanternDemoWeb.Site.Example

  example :pick, "Pick a day", "Put it in a form and it sends its id with the day.", ~S"""
  <form id="delivery-form" phx-change="delivery">
    <.calendar id="delivery" month={~D[2026-12-01]} selected={@delivery} week_start={1} />
  </form>
  <p>Delivery on {Calendar.strftime(@delivery, "%A, %d %B")}.</p>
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

  def init(socket), do: assign(socket, delivery: ~D[2026-12-24])

  def handle_event("delivery", params, socket) do
    with {_, day} <-
           Enum.find(params, fn {_, value} -> is_binary(value) and value =~ ~r/^\d{4}-/ end),
         {:ok, date} <- Date.from_iso8601(day) do
      {:noreply, assign(socket, delivery: date)}
    else
      _ -> {:noreply, socket}
    end
  end
end
