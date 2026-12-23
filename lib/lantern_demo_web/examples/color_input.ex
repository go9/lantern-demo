defmodule LanternDemoWeb.Examples.ColorInput do
  @moduledoc false
  use LanternDemoWeb.Site.Example, stage: "narrow"

  example :brand, "Pick a color", "The field shows the hex value of the color people pick.", ~S"""
  <form id="brand-form" phx-change="brand">
    <.color_input id="brand" name="brand" label="Brand color" value={@brand} />
  </form>
  <p>The server has {@brand}.</p>
  """

  example :error, "Error", "Check the value on the server like any other field.", ~S"""
  <.color_input
    id="accent"
    name="accent"
    label="Accent"
    value="#ffff00"
    errors={["is too light for white text"]}
  />
  """

  example :disabled, "Disabled", "Shows the color without letting people change it.", ~S"""
  <.color_input id="inherited" name="inherited" label="From your team" value="#1d4ed8" disabled />
  """

  def init(socket), do: assign(socket, brand: "#e8590c")

  def handle_event("brand", %{"brand" => brand}, socket),
    do: {:noreply, assign(socket, brand: brand)}
end
