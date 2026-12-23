defmodule LanternDemoWeb.Examples.EmptyState do
  @moduledoc false
  use LanternDemoWeb.Site.Example

  example :first, "Nothing yet", "Say what will be here and give the first step.", ~S"""
  <.empty_state :if={@projects == []} icon="folder" title="No projects yet">
    A project holds your tickets and deploys.
    <:actions><.button variant="solid" phx-click="create">Create a project</.button></:actions>
  </.empty_state>
  <.list_row :for={project <- @projects} title={project} description="Created just now">
    <:trailing><.button size="xs" phx-click="remove">Remove</.button></:trailing>
  </.list_row>
  """

  example :search,
          "Nothing found",
          "Repeat what people searched for and offer to clear it.",
          ~S"""
          <.empty_state icon="magnifying-glass" title="No ticket matches “refnd”">
            Check the spelling or search in all projects.
            <:actions><.button phx-click="clear-search">Clear the search</.button></:actions>
          </.empty_state>
          """

  example :done, "All done", "An empty list can be good news. Then it needs no button.", ~S"""
  <.empty_state icon="check-circle" title="Your inbox is empty" />
  """

  example :framed, "In a frame", "Where a list or a table would be.", ~S"""
  <.empty_state framed icon="inbox" title="No files yet">Files you upload show up here.</.empty_state>
  """

  def init(socket), do: assign(socket, projects: [])

  def handle_event("create", _params, socket),
    do: {:noreply, assign(socket, projects: ["Website"])}

  def handle_event("remove", _params, socket), do: {:noreply, assign(socket, projects: [])}
end
