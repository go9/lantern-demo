defmodule LanternDemoWeb.Examples.Meter do
  @moduledoc false
  use LanternDemoWeb.Site.Example, stage: "narrow"

  example :storage,
          "Storage",
          "Empty is best here, so the bar turns yellow and then red. Press the buttons.",
          ~S"""
          <div style="display: flex; justify-content: space-between; margin-bottom: 8px">Storage <span style="color: var(--lantern-fg-muted)">{@used} of 100 GB</span></div>
          <.meter value={@used} low={60} high={85} optimum={0} label="Storage" value_text={"#{@used} GB"} />
          <p style="display: flex; flex-wrap: wrap; align-items: center; gap: 10px">
            <.button size="sm" phx-click="use" phx-value-gb="-15" disabled={@used == 0}>Remove 15 GB</.button>
            <.button size="sm" phx-click="use" phx-value-gb="15" disabled={@used == 100}>Add 15 GB</.button>
          </p>
          """

  example :battery,
          "Full is best",
          "With the optimum at the other end, a low value is the bad one.",
          ~S"""
          <div :for={{room, charge} <- [{"Door", 92}, {"Window", 41}, {"Garage", 12}]}>
            <div style="display: flex; justify-content: space-between; margin-bottom: 8px">{room} <span style="color: var(--lantern-fg-muted)">{charge}%</span></div>
            <.meter value={charge} low={20} high={60} optimum={100} label={"Battery of #{room}"} />
          </div>
          """

  example :ring,
          "A small ring",
          "For one more number in a quiet place. It is grey until it is nearly full, and its words show on hover, focus and a tap.",
          ~S"""
          <div style="display: flex; align-items: center; gap: 24px">
            <.tooltip :for={tokens <- [48, 124, 170, 194]} value={"The agent remembers #{tokens}k of 200k tokens."}>
              <.meter
                shape="ring"
                value={tokens}
                max={200}
                low={160}
                high={190}
                optimum={0}
                label="Memory of the agent"
                value_text={"#{tokens}k of 200k tokens"}
              />
            </.tooltip>
          </div>
          """

  example :plain,
          "Only an amount",
          "Without low and high the bar has one color. It can have other ends than 0 and 100.",
          ~S"""
          <div style="display: flex; justify-content: space-between; margin-bottom: 8px">Acidity <span style="color: var(--lantern-fg-muted)">pH 6.4</span></div>
          <.meter value={6.4} min={0} max={14} label="Acidity" value_text="pH 6.4" size="sm" />
          """

  example :quiet,
          "Quiet, with a target",
          "Grey while all is well, so that color means something. The mark is where it should stay below.",
          ~S"""
          <.stack>
            <.meter value={42} high={90} optimum={0} target={80} quiet label="Memory of web-1" />
            <.meter value={94} high={90} optimum={0} target={80} quiet label="Memory of web-2" />
          </.stack>
          """

  example :color,
          "A color of its own",
          "For parts of one thing under each other: the color says what it is, not how good it is.",
          ~S"""
          <div :for={
            {work, minutes, color, variant} <- [
              {"Waiting for checks", 17, "info", "striped"},
              {"Commands", 11, "info", "solid"},
              {"Reading", 4, "info", "soft"}
            ]
          }>
            <div style="display: flex; justify-content: space-between; margin-bottom: 8px">{work} <span style="color: var(--lantern-fg-muted)">{minutes}m</span></div>
            <.meter value={minutes} max={17} color={color} variant={variant} label={work} value_text={"#{minutes} minutes"} />
          </div>
          """

  @accessibility [
    "The bar has no text, so write the number next to it.",
    "value_text is what a screen reader says when the bare number is not enough."
  ]

  def init(socket), do: assign(socket, used: 70)

  def handle_event("use", %{"gb" => gb}, socket),
    do: {:noreply, update(socket, :used, &min(max(&1 + String.to_integer(gb), 0), 100))}
end
