defmodule LanternDemoWeb.Examples.Command do
  @moduledoc false
  use LanternDemoWeb.Site.Example, stage: "row"

  @projects ["Website", "Mobile app", "Billing", "Data import"]

  example :search,
          "Search",
          "The server gets the text and decides what matches. This one opens with ⌘J.",
          ~S"""
          <.button phx-click={LanternUI.open_dialog("projects")}>
            Go to a project <.kbd keys={[:command, "J"]} size="xs" />
          </.button>
          <.command
            id="projects"
            label="Go to a project"
            hotkey="j"
            on_search="find-project"
            on_select="go-to"
          >
            <.command_group :if={@projects != []} label="Projects">
              <.command_item :for={project <- @projects} value={project}>{project}</.command_item>
            </.command_group>
            <.command_empty :if={@projects == []}>No project has that name.</.command_empty>
          </.command>
          """

  example :actions, "Actions", "An item can run its own event and show its shortcut.", ~S"""
  <.button phx-click={LanternUI.open_dialog("actions")}>Actions</.button>
  <.command id="actions" label="Actions" hotkey="" on_search="ignore-search">
    <.command_item value="ticket" phx-click="new-ticket">
      <:icon><.icon name="plus" /></:icon>
      New ticket
      <:shortcut>N</:shortcut>
    </.command_item>
    <.command_item value="invite" phx-click="invite">
      <:icon><.icon name="inbox" /></:icon>
      Invite someone
      <:description>By email or by link</:description>
    </.command_item>
  </.command>
  """

  example :loading, "While it searches", "Set loading when the answer takes time.", ~S"""
  <.button phx-click={LanternUI.open_dialog("slow")}>Search everything</.button>
  <.command id="slow" label="Search everything" hotkey="" on_search="ignore-search" loading>
    <:footer>Searching 12 projects</:footer>
    <.command_empty>Still looking.</.command_empty>
  </.command>
  """

  @keyboard [
    {["↓"], "Go to the next item."},
    {["Enter"], "Run the marked item."},
    {["Esc"], "Close it."}
  ]

  def init(socket), do: assign(socket, projects: @projects)

  def handle_event("find-project", %{"query" => query}, socket) do
    query = String.downcase(query)

    {:noreply,
     assign(socket,
       projects: Enum.filter(@projects, &String.contains?(String.downcase(&1), query))
     )}
  end

  def handle_event("go-to", %{"value" => project}, socket),
    do: {:noreply, LanternUI.send_toast(socket, :info, "Opening #{project}.")}

  def handle_event("ignore-search", _params, socket), do: {:noreply, socket}
end
