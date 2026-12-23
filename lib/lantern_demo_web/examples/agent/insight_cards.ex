defmodule LanternDemoWeb.Examples.Agent.InsightCards do
  @moduledoc false
  use LanternDemoWeb.Site.Example

  @months ~w(May Jun Jul Aug Sep Oct Nov Dec)

  example :insights, "Findings", "Turn the page, run along a chart, choose a part.", ~S"""
  <.insight_cards id="insights">
    <:card ask="Should I rebalance flavors?" on_ask={JS.push("ask", value: %{about: "flavors"})}>
      <p>
        The worst performer in your <.entity_chip name="@Creamery" color="warning" /> is Rocky Road:
        down <.pill color="danger">-6%</.pill> or <.pill color="danger">-$2,453.44</.pill>.
      </p>
      <.insight_chart id="compare" label="Trend" format={&percent/1}>
        <:series
          name="Mint Chip"
          values={@insights.mint}
          color="warning"
          value={percent(List.last(@insights.mint))}
          tone="danger"
        >
          -$2,377.66
        </:series>
        <:series
          name="Pistachio"
          values={@insights.pistachio}
          color="accent"
          value={percent(List.last(@insights.pistachio))}
          tone="success"
        >
          +$617.22
        </:series>
        <:actions><.badge>Snapshot</.badge></:actions>
      </.insight_chart>
    </:card>
    <:card ask="Get tips on cutting freezer costs" on_ask="ask">
      <p>
        Unusually high freezer bill in <strong>December</strong>:
        <.pill color="danger">+$1,834.66</.pill> above your average.
      </p>
      <.insight_chart id="freezer" label="Per month" labels={@months} format={unit(@metric)}>
        <:title><.icon name="arrow-trending-up" />High freezer {@metric} <.badge>Snapshot</.badge></:title>
        <:series name={@metric} values={@freezer[@metric]} color="danger" />
        <:actions>
          <.tabs_list id="metric" size="sm" active_tab={@metric} role="radiogroup" aria-label="Metric">
            <:tab name="spend" phx-click={JS.push("metric", value: %{to: "spend"})}>Spend</:tab>
            <:tab name="usage" phx-click={JS.push("metric", value: %{to: "usage"})}>Usage</:tab>
          </.tabs_list>
        </:actions>
        <b>$2,112 spent</b> <.pill color="danger">+$1,834.66</.pill> <small>vs 3 months</small>
      </.insight_chart>
    </:card>
    <:card ask="If we look at seasonals, what changes?" on_ask="ask">
      <p>You have a lot in <.entity_chip name="@Vanilla" color="warning" />: <strong>72.5%</strong> of your case.</p>
      <.insight_split id="allocation" label="Vanilla allocation">
        <:title><.entity_chip name="Vanilla" color="warning" /> allocation</:title>
        <:part name="Vanilla" percent={72.5} amount="$51,785" color="warning">
          Most of the stock is in one flavor. A late delivery would empty the case.
        </:part>
        <:part name="Chocolate" percent={22.8} amount="$16,278" color={4}>
          Sells evenly through the year. There is room for a third more.
        </:part>
        <:part name="Mint" percent={4.7} amount="$3,357" color="success">
          Two weeks left at the speed of November.
        </:part>
      </.insight_split>
    </:card>
  </.insight_cards>
  """

  script(:insights, [
    {0,
     mint: [-2.9, -3.4, -3.05, -3.86, -3.52, -4.1, -3.82, -3.6],
     pistachio: [0.22, 0.58, 0.42, 0.91, 0.76, 1.08, 0.96, 0.8]},
    {1200,
     mint: [-2.9, -3.4, -3.05, -3.86, -3.52, -4.1, -3.82, -4.41],
     pistachio: [0.22, 0.58, 0.42, 0.91, 0.76, 1.08, 0.96, 1.15]}
  ])

  example :chart, "A chart", "On its own, with a name for each point.", ~S"""
  <.insight_chart
    id="sales"
    label="Cones a day"
    labels={~w(Mon Tue Wed Thu Fri Sat Sun)}
    style="max-width: 344px"
  >
    <:series name="This week" values={[120, 135, 128, 160, 210, 340, 310]} color="accent" />
    <:series name="Last week" values={[110, 118, 131, 142, 190, 280, 265]} color="neutral" />
    <b>1,403 cones</b> <small>13% more than last week</small>
  </.insight_chart>
  """

  example :split, "A split", "On its own, without amounts.", ~S"""
  <.insight_split id="channels" label="Where people buy" style="max-width: 344px">
    <:part name="Shop" percent={61} color={1}>Most sales are on Saturday.</:part>
    <:part name="Van" percent={27} color={3}>It sells more when it stands at the lake.</:part>
    <:part name="Events" percent={12} color={4}>Three weddings in June.</:part>
  </.insight_split>
  """

  @keyboard [
    {["Tab"], "Goes to the arrows, the chart, its parts and the question."},
    {["ArrowLeft", "ArrowRight"], "On a chart: the value before or after."},
    {["Home", "End"], "The first and the last value."},
    {["Escape"], "Takes the values away."}
  ]
  @accessibility [
    "A chart is a slider: screen readers hear the values of the point it is on.",
    "They hear the number of the page when it turns."
  ]

  def init(socket) do
    assign(socket,
      months: @months,
      metric: "spend",
      freezer: %{
        "spend" => [274, 289, 264, 307, 331, 1210, 1718, 2112],
        "usage" => [18, 19, 17, 21, 22, 58, 81, 96]
      }
    )
  end

  def handle_event("metric", %{"to" => metric}, socket),
    do: {:noreply, assign(socket, metric: metric)}

  def percent(value),
    do: "#{if value > 0, do: "+"}#{:erlang.float_to_binary(value * 1.0, decimals: 2)}%"

  def unit("spend"),
    do: &"$#{&1 |> Integer.to_string() |> String.replace(~r/(?<=\d)(?=(\d{3})+$)/, ",")}"

  def unit("usage"), do: &"#{&1} kWh"
end
