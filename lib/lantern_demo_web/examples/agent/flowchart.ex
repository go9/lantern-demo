defmodule LanternDemoWeb.Examples.Agent.Flowchart do
  @moduledoc false
  use LanternDemoWeb.Site.Example

  @properties ~w(flavor topping size scoops)
  @flavors [
    %{label: "Rocky Road", value: "Rocky Road", description: "Classic"},
    %{label: "Mint Chip", value: "Mint Chip", description: "Classic"},
    %{label: "Pistachio", value: "Pistachio", description: "Seasonal"},
    %{label: "Bubblegum", value: "Bubblegum", description: "Retro"}
  ]
  @toppings [
    "Brown butter bourbon brittle crunch",
    "Rainbow sprinkles",
    "Hot fudge",
    "Candied pecans"
  ]

  example :order,
          "Trigger and condition",
          "Press the trigger, change the condition, or drag a card. The line follows.",
          ~S"""
          <.flowchart
            id="order"
            label="What happens to a new order"
            selected={@order.selected}
            on_select="select"
          >
            <:step
              id="trigger"
              kind="Trigger"
              title="New order created"
              caption="Trigger when a new order is created"
              icon="inbox"
              color="#9a5cff"
            />
            <:step
              :if={@order.steps > 1}
              id="check"
              kind="If / Else"
              title="Flavor and topping"
              color="#f09a2f"
              width={356}
              height={104}
            >
              <.flowchart_rule id="flavor" word="If" subject="order" icon="inbox" on_change="rule">
                <.select id="if-property" name="if[property]" label="Property" value={@rules["if"]["property"]} options={@properties} />
                is
                <.select id="if-value" name="if[value]" label="Value" value={@rules["if"]["value"]} options={@flavors} />
              </.flowchart_rule>
              <.flowchart_rule id="topping" word="and" subject="order" icon="inbox" on_change="rule">
                <.select id="and-property" name="and[property]" label="Property" value={@rules["and"]["property"]} options={@properties} />
                is
                <.select id="and-value" name="and[value]" label="Value" value={@rules["and"]["value"]} options={@toppings} />
              </.flowchart_rule>
            </:step>
          </.flowchart>
          """

  script(:order, [
    {0, steps: 1, selected: nil},
    {900, steps: 2},
    {900, selected: "check"},
    {1400, selected: nil}
  ])

  example :branches,
          "Branches",
          "A step can follow any other, and the server keeps the places of moved cards.",
          ~S"""
          <.flowchart
            id="freezer"
            label="What happens when a freezer runs warm"
            on_move="move"
            on_reset="reset"
          >
            <:step
              :for={step <- @steps}
              id={step.id}
              kind={step[:kind]}
              title={step.title}
              icon={step.icon}
              color={step[:color]}
              from={step[:from]}
              from_label={step[:on]}
              width={step[:width] || 168}
              x={@places[step.id]["x"]}
              y={@places[step.id]["y"]}
            />
          </.flowchart>
          """

  example :ways,
          "Two ways in",
          "A step can wait for more than one, and one that starts something follows none.",
          ~S"""
          <.flowchart id="ways" label="How an order gets to the kitchen">
            <:step id="web" title="Web shop" caption="Paid online" width={168} />
            <:step id="counter" title="Counter" caption="Paid in cash" from={[]} width={168} />
            <:step id="ticket" title="Print a ticket" from={["web", "counter"]} width={220} />
          </.flowchart>
          """

  @keyboard [
    {["Tab"], "Goes through the cards and their lists, in the order of the steps."},
    {["Enter"], "Selects the card, and once more lets it go."},
    {["↑", "→", "↓", "←"], "Moves a card, with Shift further. On the canvas, pans."},
    {["+", "−", "0"], "Zooms, and shows everything again."},
    {["Esc"], "Lets the selection go."}
  ]
  @accessibility [
    "A card is a button with its kind and title. The lines are a list: “Trigger: New order created connects to …”.",
    "The lists of a condition have a label that only screen readers hear."
  ]

  def init(socket) do
    assign(socket,
      properties: @properties,
      flavors: @flavors,
      toppings: @toppings,
      rules: %{
        "if" => %{"property" => "flavor", "value" => "Rocky Road"},
        "and" => %{"property" => "topping", "value" => hd(@toppings)}
      },
      places: %{},
      steps: [
        %{
          id: "warm",
          kind: "Trigger",
          title: "A freezer runs warm",
          width: 220,
          icon: "exclamation-circle",
          color: "#9a5cff"
        },
        %{
          id: "open",
          kind: "If / Else",
          title: "Is the shop open?",
          width: 220,
          icon: "clock",
          color: "#f09a2f"
        },
        %{id: "call", title: "Call the lead", icon: "sparkles", from: "open", on: "Yes"},
        %{id: "move", title: "Book a cold van", icon: "map-pin", from: "open", on: "No"}
      ]
    )
  end

  def handle_event("select", %{"id" => id}, socket) do
    id = if id != socket.assigns.order.selected, do: id
    {:noreply, play(socket, :order, [{0, steps: 2, selected: id}])}
  end

  def handle_event("rule", params, socket),
    do: {:noreply, update(socket, :rules, &Map.merge(&1, Map.take(params, ["if", "and"])))}

  def handle_event("move", %{"id" => id} = place, socket),
    do: {:noreply, update(socket, :places, &Map.put(&1, id, place))}

  def handle_event("reset", _params, socket), do: {:noreply, assign(socket, places: %{})}
end
