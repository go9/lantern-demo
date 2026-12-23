defmodule LanternDemoWeb.Examples.Card do
  @moduledoc false
  use LanternDemoWeb.Site.Example

  example :basic, "Title, content and actions", "One card for one thing.", ~S"""
  <.card title="Website" description="Deployed 2 hours ago">
    <:actions>
      <.badge color={if @paused, do: "neutral", else: "success"}>
        {if @paused, do: "Paused", else: "Live"}
      </.badge>
    </:actions>
    1,284 people visited it today.
    <:footer>
      <.button size="sm" phx-click="pause">{if @paused, do: "Resume", else: "Pause"}</.button>
    </:footer>
  </.card>
  """

  example :flush, "Around a list", "Flush removes the padding, so rows reach the edge.", ~S"""
  <.card title="Team" flush>
    <.list_row title="Priya Shah" subtitle="Admin" />
    <.list_row title="Tom Becker" subtitle="Member" />
  </.card>
  """

  example :grid, "In a grid", "The grid fits as many as there is room for.", ~S"""
  <.card_grid min="12rem">
    <.card
      :for={{name, count} <- [{"Website", 12}, {"Mobile app", 7}, {"Billing", 3}]}
      title={name}
      icon="folder"
    >
      {count} open tickets
    </.card>
  </.card_grid>
  """

  def init(socket), do: assign(socket, paused: false)
  def handle_event("pause", _params, socket), do: {:noreply, update(socket, :paused, &(!&1))}
end
