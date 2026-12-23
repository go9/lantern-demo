defmodule LanternDemoWeb.Examples.Slider do
  @moduledoc false
  use LanternDemoWeb.Site.Example, stage: "narrow"

  example :seats, "Pick a number", "The server hears about it when the thumb stops.", ~S"""
  <form id="seats-form" phx-change="seats">
    <.slider
      id="seats"
      name="seats"
      label="Seats"
      min={1}
      max={50}
      value={@seats}
      value_text="{value} seats"
      phx-debounce="100"
    />
  </form>
  <p>{@seats} seats cost ${@seats * 12} per month.</p>
  """

  example :steps, "Steps", "Steps keep the value to amounts you can offer.", ~S"""
  <.slider
    id="storage"
    name="storage"
    label="Storage"
    min={0}
    max={500}
    step={50}
    value={200}
    value_text="{value} GB"
  />
  """

  example :states, "Error and disabled", "Say which values work.", ~S"""
  <.stack>
    <.slider
      id="limit"
      name="limit"
      label="Spending limit"
      value={95}
      errors={["is above your plan's limit of 80"]}
    />
    <.slider id="share" name="share" label="Traffic to the new version" value={25} disabled />
  </.stack>
  """

  @keyboard [
    {["→", "↑"], "One step up."},
    {["←", "↓"], "One step down."},
    {["Page Up", "Page Down"], "A tenth of the range."},
    {["Home"], "Go to the smallest value."},
    {["End"], "Go to the largest value."}
  ]

  def init(socket), do: assign(socket, seats: 10)

  def handle_event("seats", %{"seats" => seats}, socket),
    do: {:noreply, assign(socket, seats: String.to_integer(seats))}
end
