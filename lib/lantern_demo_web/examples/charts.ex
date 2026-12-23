defmodule LanternDemoWeb.Examples.Charts do
  @moduledoc false
  use LanternDemoWeb.Site.Example

  @days Date.range(~D[2026-12-09], ~D[2026-12-22])
  @orders [31, 28, 35, 42, 40, 33, 36, 44, 46, 43, 51, 47, 45, 52]
  @earlier [22, 25, 24, 29, 33, 30, 28, 31, 36, 34, 39, 35, 38, 37]
  @refunds [2, 1, 3, 2, 4, 2, 1, 2, 3, 2, 2, 5, 2, 1]

  example :line,
          "Over time",
          "One line for each series. Point at the chart, or use the arrow keys, to read a day. A click in the legend hides a series.",
          ~S"""
          <.time_series_chart series={@traffic} aria_label="Orders and refunds per day" />
          """

  example :card,
          "In a card",
          "Put the number people look for in front of the chart, and the period next to it.",
          ~S"""
          <.chart_card title="Sign-ups" value={@total}>
            <:actions>
              <.button
                :for={days <- [7, 14]}
                size="sm"
                pressed={@days == days}
                phx-click="days"
                phx-value-days={days}
              >
                {days} days
              </.button>
            </:actions>
            <.time_series_chart
              type="area"
              series={@signups}
              aria_label={"Sign-ups in the last #{@days} days"}
            />
          </.chart_card>
          """

  example :bars,
          "Bars that open",
          "Bars are for amounts per day or month. With on_select the reader opens one.",
          ~S"""
          <.time_series_chart
            id="revenue"
            type="bar"
            series={@revenue}
            value_format={:currency}
            reference_lines={[%{label: "Target", value: 700}]}
            on_select="open_day"
            aria_label="Revenue per day"
          />
          <p role="status">{@opened}</p>
          """

  example :horizontal,
          "Long names",
          "Names have more room next to horizontal bars. Sort them by value.",
          ~S"""
          <.time_series_chart
            type="bar"
            orientation="horizontal"
            series={@regions}
            value_format={:currency}
            height={200}
            aria_label="Revenue per region"
          />
          """

  example :stacked,
          "Parts of a total",
          "Stack series that add up. The values end with their total. Use stacked_area for many days.",
          ~S"""
          <.time_series_chart type="stacked_bar" series={@channels} aria_label="Orders per channel" />
          """

  example :compare,
          "Next to before",
          "A dashed line for an earlier period, and a mark where something happened.",
          ~S"""
          <.time_series_chart
            series={[hd(@traffic)]}
            comparison={@earlier}
            annotations={[%{label: "New checkout", x: ~D[2026-12-15]}]}
            curve="monotone"
            aria_label="Orders per day, and two weeks earlier"
          />
          """

  example :spark,
          "Sparkline",
          "The shape of a trend, next to its number. Say what it shows when nothing else does.",
          ~S"""
          <.sparkline series={[8, 12, 9, 15, 14, 21, 18, 24]} aria_label="Load is rising" />
          <.sparkline
            variant="bar"
            height={24}
            series={[3, 5, 0, 2, 8, 6, 7, 4, 0, 0, 9, 5, 6, 8]}
            aria_label="Orders per day, for two weeks"
            style="max-width: 12rem"
          />
          """

  @keyboard [
    {["Tab"], "Move to the chart, which is one stop, and then to each name in its legend."},
    {["Space"], "On a name in the legend: hide or show that series."},
    {["→", "←"], "Read the next or the previous value. On horizontal bars also ↓ and ↑."},
    {["Home", "End"], "Go to the first or the last value."},
    {["PgUp", "PgDn"], "Move ten values."},
    {["Enter"], "Open the value, when the chart has on_select."},
    {["Esc"], "Hide the values."}
  ]

  @accessibility [
    "Say what the chart shows in aria_label. Screen readers say it with the values of each place.",
    "They also get a table of all values, with the reference lines and annotations. With data_table=\"disclosure\" everyone can open it.",
    "The legend and the values name each series, so nobody has to tell colors apart.",
    "The title of a chart_card is an h2. When it is under another heading, bring your own in the heading slot."
  ]

  def init(socket) do
    socket
    |> assign(
      traffic: [series("Orders", @orders), series("Refunds", @refunds)],
      revenue: [series("Revenue", Enum.map(@orders, &(&1 * 19)))],
      earlier: [series("Two weeks earlier", @earlier)],
      channels: [
        series("Web", Enum.map(@orders, &div(&1, 2))),
        series("App", Enum.map(@orders, &div(&1, 3))),
        series("Phone", @refunds)
      ],
      regions: [
        %{
          label: "Revenue",
          points: [
            %{x: "Europe, Middle East and Africa", y: 5200},
            %{x: "North America", y: 4250},
            %{x: "Asia", y: 3100},
            %{x: "South America", y: 800}
          ]
        }
      ],
      opened: "Choose a day."
    )
    |> days(14)
  end

  def handle_event("days", %{"days" => days}, socket) when days in ~w(7 14),
    do: {:noreply, days(socket, String.to_integer(days))}

  def handle_event("open_day", %{"x" => day, "values" => %{"Revenue" => revenue}}, socket),
    do: {:noreply, assign(socket, :opened, "#{day}: $#{revenue}")}

  defp days(socket, days) do
    signups = series("Sign-ups", Enum.take(@orders, -days))
    total = signups.points |> Enum.map(& &1.y) |> Enum.sum()
    assign(socket, days: days, total: total, signups: [signups])
  end

  # The values end today.
  defp series(label, values) do
    days = Enum.take(@days, -length(values))
    %{id: label, label: label, points: Enum.zip_with(days, values, &%{x: &1, y: &2})}
  end
end
