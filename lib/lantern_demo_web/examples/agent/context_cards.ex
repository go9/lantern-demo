defmodule LanternDemoWeb.Examples.Agent.ContextCards do
  @moduledoc false
  use LanternDemoWeb.Site.Example

  @chunks [
    %{
      title: "Vendor onboarding rule",
      size: "290 characters",
      text:
        "Cold-chain certification must be verified before a new dairy can be added to the reorder workflow.",
      file: "Dairy Onboarding SOP.pdf",
      kind: "PDF",
      color: "danger"
    },
    %{
      title: "Seasonal demand row",
      size: "1,250 characters",
      text:
        "Q4 velocity table: pistachio +18%, vanilla +6%, rocky road -11%; retire flavors below 40 scoops weekly.",
      file: "Sales Velocity Export.csv",
      kind: "CSV",
      color: "success"
    }
  ]

  example :chunks, "Passages", "Two of the 32 passages an answer is based on.", ~S"""
  <.context_cards label="All chunks" count={32}>
    <:card
      :for={chunk <- @chunks.found}
      title={chunk.title}
      detail={chunk.size}
      source={chunk.file}
      badge={chunk.kind}
      color={chunk.color}
      href="https://example.com/files"
    >
      {chunk.text}
    </:card>
  </.context_cards>
  """

  script(:chunks, [{0, found: @chunks}])

  example :arriving, "One by one", "Add a passage when the agent finds it.", ~S"""
  <.context_cards label="Found so far" count={length(@arriving.found)}>
    <:card :for={chunk <- @arriving.found} title={chunk.title} source={chunk.file}>
      {chunk.text}
    </:card>
  </.context_cards>
  """

  script(:arriving, [{0, found: []}, {900, found: Enum.take(@chunks, 1)}, {1200, found: @chunks}])

  example :links, "In your app", "A source can be a page of your app, or no link at all.", ~S"""
  <.context_cards>
    <:card title="Winter flavors" source="Chat of May 4" badge="C" navigate="/components/chat">
      Chestnut sold out twice last December.
    </:card>
    <:card title="Opening hours" source="Said by you">Closed on Mondays until March.</:card>
  </.context_cards>
  """

  @accessibility [
    "The passages are a list, so screen readers say how many there are.",
    "The badge repeats what the name of the file says. Screen readers skip it."
  ]
end
