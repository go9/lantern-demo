defmodule LanternDemoWeb.Examples.Charts do
  @moduledoc false
  use LanternDemoWeb.Site.Example

  @days Date.range(~D[2026-12-09], ~D[2026-12-22])
  @orders [31, 28, 35, 42, 40, 33, 36, 44, 46, 43, 51, 47, 45, 52]
  @refunds [2, 1, 3, 2, 4, 2, 1, 2, 3, 2, 2, 5, 2, 1]

  example :line,
          "Over time",
          "The server draws the lines. Point at the chart or use the arrow keys to read a day.",
          ~S"""
          <.time_series_chart
            id="orders-over-time"
            series={@series}
            aria_label="Orders and refunds per day"
          />
          """

  example :bars, "Bars", "For amounts per day or month. Set the format to show units.", ~S"""
  <.time_series_chart
    id="revenue-bars"
    type={:bar}
    series={@revenue}
    value_format={:currency}
    aria_label="Revenue per day"
  />
  """

  example :card,
          "In a card",
          "Put the number people look for in front of the chart, and the period next to it.",
          ~S"""
          <.chart_card id="signups-card" title="Sign-ups" value={@total}>
            <:range_controls>
              <.tabs_list
                id="signups-range"
                size="sm"
                active_tab={@range}
                role="radiogroup"
                aria-label="Period"
              >
                <:tab :for={range <- ~w(7 14)} name={range} phx-click="range" phx-value-tab={range}>
                  {range} days
                </:tab>
              </.tabs_list>
            </:range_controls>
            <.time_series_chart
              id="signups-chart"
              type={:area}
              height={180}
              series={@signups}
              aria_label={"Sign-ups in the last #{@range} days"}
            />
          </.chart_card>
          """

  example :spark,
          "Sparkline",
          "The shape of a trend, without axes. Say what it shows in the label.",
          ~S"""
          <.sparkline
            id="load-spark"
            series={[8, 12, 9, 15, 14, 21, 18, 24]}
            height={48}
            aria_label="Load is rising"
          />
          """

  def init(socket) do
    socket
    |> assign(
      series: [
        %{id: "orders", label: "Orders", points: points(@orders)},
        %{id: "refunds", label: "Refunds", points: points(@refunds)}
      ],
      revenue: [%{id: "revenue", label: "Revenue", points: points(Enum.map(@orders, &(&1 * 19)))}]
    )
    |> range("14")
  end

  def handle_event("range", %{"tab" => range}, socket) when range in ~w(7 14),
    do: {:noreply, range(socket, range)}

  defp range(socket, range) do
    points = @orders |> points() |> Enum.take(-String.to_integer(range))
    total = points |> Enum.map(& &1.y) |> Enum.sum()

    assign(socket,
      range: range,
      total: total,
      signups: [%{id: "signups", label: "Sign-ups", points: points}]
    )
  end

  defp points(values), do: Enum.zip_with(@days, values, &%{x: &1, y: &2})
end
