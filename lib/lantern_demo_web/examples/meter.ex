defmodule LanternDemoWeb.Examples.Meter do
  @moduledoc false
  use LanternDemoWeb.Site.Example, stage: "narrow"

  example :storage,
          "Storage",
          "Empty is best here, so the bar turns yellow and then red. Press the buttons.",
          ~S"""
          <div class="caption">Storage <span>{@used} of 100 GB</span></div>
          <.meter value={@used} low={60} high={85} optimum={0} label="Storage" value_text={"#{@used} GB"} />
          <p class="row">
            <.button size="sm" phx-click="use" phx-value-gb="-15" disabled={@used == 0}>Remove 15 GB</.button>
            <.button size="sm" phx-click="use" phx-value-gb="15" disabled={@used == 100}>Add 15 GB</.button>
          </p>
          """

  example :battery,
          "Full is best",
          "With the optimum at the other end, a low value is the bad one.",
          ~S"""
          <div :for={{room, charge} <- [{"Door", 92}, {"Window", 41}, {"Garage", 12}]}>
            <div class="caption">{room} <span>{charge}%</span></div>
            <.meter value={charge} low={20} high={60} optimum={100} label={"Battery of #{room}"} />
          </div>
          """

  example :plain,
          "Only an amount",
          "Without low and high the bar has one color. It can have other ends than 0 and 100.",
          ~S"""
          <div class="caption">Acidity <span>pH 6.4</span></div>
          <.meter value={6.4} min={0} max={14} label="Acidity" value_text="pH 6.4" size="sm" />
          """

  @accessibility [
    "The bar has no text, so write the number next to it.",
    "value_text is what a screen reader says when the bare number is not enough."
  ]

  def init(socket), do: assign(socket, used: 70)

  def handle_event("use", %{"gb" => gb}, socket),
    do: {:noreply, update(socket, :used, &min(max(&1 + String.to_integer(gb), 0), 100))}
end
