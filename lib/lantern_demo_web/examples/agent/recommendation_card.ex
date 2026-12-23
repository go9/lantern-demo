defmodule LanternDemoWeb.Examples.Agent.RecommendationCard do
  @moduledoc false
  use LanternDemoWeb.Site.Example

  example :restock, "Suggestion", "Open the alternatives, pick one, or accept.", ~S"""
  <.recommendation_card
    id="restock"
    title="Want me to place this restock order?"
    selected={@restock.option}
    accepted={@restock.accepted}
    on_select="choose"
    on_accept="accept"
  >
    <:option value="cones" title="Reorder from Cone King · 7-day lead" confidence={3}>
      Reorder waffle cones from <.entity_chip name="Cone King" color="warning" /> with lead time
      <.pill color="success">7 days</.pill>
    </:option>
    <:option
      value="vanilla"
      title="Switch to Vanilla Madagascar"
      confidence={2}
      action="Configure"
    >
      Switch vanilla to <.pill>Vanilla Madagascar</.pill> for peak season.
    </:option>
    <:option
      value="full"
      title="Full restock across every SKU"
      confidence={0}
      action="Accept full restock"
    >
      Fall back to a <b>full restock</b> across every SKU.
    </:option>
  </.recommendation_card>
  """

  script(:restock, [{0, option: nil, accepted: false}])

  example :single, "Without alternatives", "One option, in your own words.", ~S"""
  <.recommendation_card title="Archive 12 old flavors?" on_accept="archive">
    <:option value="archive" title="Archive" confidence={1} label="Two are still on a menu">
      Nobody has ordered them since <.pill>March</.pill>.
    </:option>
  </.recommendation_card>
  """

  example :accepted, "Accepted", "Set it when the work is under way.", ~S"""
  <.recommendation_card title="Move the Friday delivery?" accepted>
    <:option value="move" title="Thursday at 9" confidence={2} label="One driver is free">
      Deliver to <.entity_chip name="Cedar Farms" /> on <b>Thursday at 9</b>.
    </:option>
  </.recommendation_card>
  """

  @accessibility [
    "The bars repeat what the words beside them say. Screen readers skip them.",
    "Screen readers hear “Accepted” when the person has accepted."
  ]

  def handle_event("choose", %{"option" => option}, socket),
    do: {:noreply, play(socket, :restock, [{0, option: option, accepted: false}])}

  def handle_event("accept", _params, socket),
    do: {:noreply, play(socket, :restock, [{0, accepted: true}])}
end
