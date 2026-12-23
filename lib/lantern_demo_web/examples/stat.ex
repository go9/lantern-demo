defmodule LanternDemoWeb.Examples.Stat do
  @moduledoc false
  use LanternDemoWeb.Site.Example

  example :grid, "In a row", "Three or four numbers that answer one question.", ~S"""
  <.stat_grid>
    <:stat label="Revenue today" value={"$#{@revenue}"} description="Up 12% on yesterday" />
    <:stat label="Orders" value={@orders} />
    <:stat label="Refunds" value="1" color="warning" />
  </.stat_grid>
  <p><.button size="sm" phx-click="order">Add an order of $40</.button></p>
  """

  example :card,
          "With a trend",
          "Give the line a label, because a screen reader cannot see it.",
          ~S"""
          <.stat_card
            id="active-users"
            label="Active users"
            value="1,284"
            description="Up 6% on last week"
            sparkline_series={[980, 1010, 1100, 1090, 1180, 1284]}
            sparkline_label="Active users over six weeks, rising"
          />
          """

  example :link, "As a link", "The whole card leads to the details.", ~S"""
  <.stat_card
    label="Failed deploys"
    value="2"
    color="danger"
    description="See the timeline"
    navigate="/components/timeline"
  />
  """

  example :target,
          "Against a target",
          "Explain the number behind an i, and say in words whether it is good.",
          ~S"""
          <.stat_card
            id="on-time"
            label="On time"
            value="93%"
            hint="Parcels at the door before 6 pm, of all parcels of the day."
            description="Target: 90%"
          >
            <.badge size="sm" color="success">On target</.badge>
          </.stat_card>
          """

  def init(socket), do: assign(socket, revenue: 860, orders: 21)

  def handle_event("order", _params, socket),
    do: {:noreply, socket |> update(:revenue, &(&1 + 40)) |> update(:orders, &(&1 + 1))}
end
