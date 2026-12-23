defmodule LanternDemoWeb.Examples.Agent.FineTuneCard do
  @moduledoc false
  use LanternDemoWeb.Site.Example

  @fresh %{
    "layout" => "row",
    "width" => "324",
    "height" => "96",
    "radius" => "28",
    "opacity" => "100",
    "type" => nil
  }

  example :card,
          "Card",
          "Drag a name, type, or use the arrow keys. The agent and you change the same values.",
          ~S"""
          <.fine_tune_card
            id="flavor-card"
            title="Flavor card"
            state={@card.state}
            label={@card.label}
            on_change="tune"
          >
            <:choice
              :let={layout}
              name="layout"
              label="Layout"
              value={@card.values["layout"]}
              options={[{"Row", "row"}, {"Column", "column"}, {"Grid", "grid"}]}
            >
              <svg width="22" height="14" fill="none" stroke="currentColor" stroke-width="1.2" stroke-linejoin="round">
                <path d={
                  %{
                    "row" => "M1 5h4v4H1zm8 0h4v4H9zm8 0h4v4h-4z",
                    "column" => "M9 1h4v4H9zm0 8h4v4H9z",
                    "grid" => "M5 1h4v4H5zm8 0h4v4h-4zM5 9h4v4H5zm8 0h4v4h-4z"
                  }[layout]
                } />
              </svg>
            </:choice>
            <:number name="width" label="Width" short="W" value={@card.values["width"]} default={324} min={40} max={999} />
            <:number name="height" label="Height" short="H" value={@card.values["height"]} default={96} min={24} max={999} />
            <:number name="radius" label="Radius" value={@card.values["radius"]} default={28} max={64} />
            <:number name="opacity" label="Opacity" value={@card.values["opacity"]} default={100} suffix="%" />
            <:select
              name="type"
              label="Type"
              value={@card.values["type"]}
              options={["Seasonal", "Classic", "Limited"]}
              placeholder="Select type"
            />
          </.fine_tune_card>
          """

  script(:card, [
    {0, values: @fresh, state: "working", label: "Adjusting"},
    {1200, values: %{@fresh | "radius" => "16"}},
    {900, values: %{@fresh | "radius" => "16", "layout" => "grid"}},
    {900, values: %{@fresh | "radius" => "16", "layout" => "grid", "width" => "280"}},
    {900,
     state: "edited",
     label: nil,
     values: %{
       @fresh
       | "radius" => "16",
         "layout" => "grid",
         "width" => "280",
         "type" => "Seasonal"
     }}
  ])

  example :plain, "Words and decimals", "Options without a picture, and steps of a tenth.", ~S"""
  <.fine_tune_card id="voice" title="Voice" on_change="voice">
    <:choice name="tone" label="Tone" value={@voice["tone"]} options={["Warm", "Plain"]} />
    <:number name="speed" label="Speed" value={@voice["speed"]} min={0.5} max={2} step={0.1} suffix="×" />
    <:number name="pause" label="Pause" value={@voice["pause"]} max={2000} step={50} suffix="ms" />
  </.fine_tune_card>
  """

  example :working,
          "The agent at work",
          "Without a label it says what the state is. Nothing here is required but a title.",
          ~S"""
          <.fine_tune_card id="cone" title="Cone" state="working" on_change="cone">
            <:number name="scoops" label="Scoops" value={@cone["scoops"]} default={2} min={1} max={5} />
            <:select name="shape" label="Shape" value={@cone["shape"]} options={["Waffle", "Sugar", "Cup"]} />
          </.fine_tune_card>
          """

  @keyboard [
    {["Tab"], "Goes to the next number, choice or list."},
    {["↑", "↓"], "One step up or down in a number."},
    {["Shift", "↑"], "Ten steps up."},
    {["←", "→"], "Chooses the option beside it."}
  ]
  @accessibility [
    "The name beside a number is a handle for the mouse. The number itself takes the keyboard.",
    "Screen readers hear “Adjusting” and “Edited” when the state changes."
  ]

  def init(socket),
    do:
      assign(socket,
        voice: %{"tone" => "Warm", "speed" => "1.0", "pause" => "250"},
        cone: %{"scoops" => "3", "shape" => "Waffle"}
      )

  def handle_event("tune", params, socket) do
    values = Map.take(params, Map.keys(@fresh))
    state = if values == @fresh, do: nil, else: "edited"
    {:noreply, play(socket, :card, [{0, values: values, state: state, label: nil}])}
  end

  def handle_event("voice", params, socket), do: {:noreply, assign(socket, voice: params)}
  def handle_event("cone", params, socket), do: {:noreply, assign(socket, cone: params)}
end
