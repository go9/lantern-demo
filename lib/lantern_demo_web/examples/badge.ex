defmodule LanternDemoWeb.Examples.Badge do
  @moduledoc false
  use LanternDemoWeb.Site.Example, stage: "row"

  example :status, "Status", "Color helps, but the word says it.", ~S"""
  <.badge color="success">Active</.badge>
  <.badge color="warning">Trial</.badge>
  <.badge color="danger">Past due</.badge>
  <.badge color="info">Invited</.badge>
  <.badge>Archived</.badge>
  """

  example :variants,
          "Variants",
          "Soft in lists, solid for the one that matters, outline for tags.",
          ~S"""
          <.badge variant="soft" color="accent">Soft</.badge>
          <.badge variant="solid" color="accent">Solid</.badge>
          <.badge variant="outline" color="accent">Outline</.badge>
          """

  example :count, "Count", "Next to a word, in a button or a tab.", ~S"""
  <.button phx-click="read">
    Inbox
    <.badge :if={@unread > 0} count size="sm" color="accent" variant="solid">{@unread}</.badge>
  </.button>
  """

  example :sizes, "Sizes", "Match the text next to it.", ~S"""
  <.badge :for={size <- ~w(sm md lg)} size={size}>{size}</.badge>
  """

  def init(socket), do: assign(socket, unread: 4)

  def handle_event("read", _params, socket),
    do: {:noreply, update(socket, :unread, &if(&1 == 0, do: 4, else: &1 - 1))}
end
