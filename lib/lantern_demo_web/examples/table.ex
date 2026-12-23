defmodule LanternDemoWeb.Examples.Table do
  @moduledoc false
  use LanternDemoWeb.Site.Example

  example :basic, "Rows and columns", "For a short list that needs no sorting or paging.", ~S"""
  <.table>
    <.table_head>
      <:col>Service</:col>
      <:col>Version</:col>
      <:col>Status</:col>
    </.table_head>
    <.table_body>
      <.table_row :for={{service, version, color, status} <- @services}>
        <:cell>{service}</:cell>
        <:cell><code>{version}</code></:cell>
        <:cell>
          <.badge color={color}>{status}</.badge>
        </:cell>
      </.table_row>
    </.table_body>
  </.table>
  """

  example :selected, "Marked row", "Mark the row that the rest of the page is about.", ~S"""
  <.table>
    <.table_head>
      <:col>Region</:col>
      <:col>Response time</:col>
      <:col><span class="lui-sr-only">Action</span></:col>
    </.table_head>
    <.table_body>
      <.table_row
        :for={{region, time} <- [{"Frankfurt", "18 ms"}, {"Paris", "24 ms"}, {"London", "31 ms"}]}
        selected={region == @region}
      >
        <:cell>{region}</:cell>
        <:cell>{time}</:cell>
        <:cell>
          <.button size="xs" phx-click="region" phx-value-name={region} disabled={region == @region}>
            {if region == @region, do: "In use", else: "Use"}
          </.button>
        </:cell>
      </.table_row>
    </.table_body>
  </.table>
  """

  example :numbers, "Numbers", "Line up numbers on the right with a class of your own.", ~S"""
  <.table>
    <.table_head>
      <:col>Plan</:col>
      <:col class="number">Seats</:col>
      <:col class="number">Per month</:col>
    </.table_head>
    <.table_body>
      <.table_row :for={
        {plan, seats, price} <- [
          {"Free", 3, "$0"},
          {"Team", 20, "$240"},
          {"Business", 150, "$2,100"}
        ]
      }>
        <:cell>{plan}</:cell>
        <:cell class="number">{seats}</:cell>
        <:cell class="number">{price}</:cell>
      </.table_row>
    </.table_body>
  </.table>
  """

  def init(socket) do
    assign(socket,
      region: "Paris",
      services: [
        {"web", "4f1c2ab", "info", "Deploying"},
        {"api", "9be0d13", "success", "Live"},
        {"worker", "77aa410", "danger", "Failed"}
      ]
    )
  end

  def handle_event("region", %{"name" => name}, socket),
    do: {:noreply, assign(socket, region: name)}
end
