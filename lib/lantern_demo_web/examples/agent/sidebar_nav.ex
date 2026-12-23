defmodule LanternDemoWeb.Examples.Agent.SidebarNav do
  @moduledoc false
  use LanternDemoWeb.Site.Example

  @chats [
    {"suppliers", "Supplier records"},
    {"todos", "Urgent to-dos this morning"},
    {"flavor", "Flavor page ticket"},
    {"workload", "Workload summary"},
    {"offboarding", "Off-board a supplier"},
    {"restock", "Batch restock function"},
    {"edits", "Propose flavor edits"},
    {"subway", "Subway surfing"}
  ]

  example :sidebar,
          "Sidebar",
          "Fold it to its icons, search the chats, open the workspace.",
          ~S"""
          <div style="height: 37.5rem">
            <.sidebar_nav id="sidebar" label="Creamery Ops">
              <:logo><.icon name="sparkles" /></:logo>
              <:workspace name="Creamery Ops">
                <.dropdown_button phx-click="workspace">
                  <.avatar initials="C" size="xs" shape="square" /> Creamery Ops <.icon name="check" />
                </.dropdown_button>
                <.dropdown_separator />
                <.dropdown_button phx-click="workspace"><.icon name="plus" />New workspace</.dropdown_button>
                <.dropdown_button phx-click="workspace">
                  <.icon name="adjustments-horizontal" />Workspace settings
                </.dropdown_button>
                <.dropdown_button phx-click="workspace">
                  <.icon name="arrow-up-tray" />Invite team members
                </.dropdown_button>
                <.dropdown_separator />
                <.dropdown_button phx-click="workspace"><.icon name="arrow-right" />Sign out</.dropdown_button>
              </:workspace>
              <:item label="New chat" on_click="new"><.icon name="pencil-square" /></:item>
              <:item label="Home" active={@sidebar.at == "home"} on_click={JS.push("go", value: %{to: "home"})}>
                <.icon name="squares-2x2" />
              </:item>
              <:item
                label="Invite users"
                count={@sidebar.invited}
                active={@sidebar.at == "invite"}
                on_click={JS.push("go", value: %{to: "invite"})}
              >
                <.icon name="plus" />
              </:item>
              <:chat
                :for={{id, title} <- @sidebar.chats}
                id={"chat-" <> id}
                label={title}
                active={id == @sidebar.at}
                on_click={JS.push("go", value: %{to: id})}
              />
              <:footer><.button phx-click="upgrade">Upgrade</.button></:footer>
            </.sidebar_nav>
          </div>
          """

  script(:sidebar, [
    {0, chats: @chats, at: "home", invited: "3/10"},
    {1200, chats: [{"new", "New chat"} | @chats], at: "new"},
    {1400, chats: [{"new", "Mint chip against last summer"} | @chats]},
    {1200, invited: "4/10"}
  ])

  example :own, "Your own list", "Rows with data-glide-row are searched and highlighted.", ~S"""
  <div style="height: 18rem">
    <.sidebar_nav id="tickets" label="Tickets" list_label="Tickets" collapsible={false}>
      <:list_action>
        <.button size="icon-sm" variant="ghost" aria-label="Filter" phx-click="filter">
          <.icon name="funnel" />
        </.button>
      </:list_action>
      <:list>
        <button
          :for={{state, title} <- @tickets}
          type="button"
          phx-click="open"
          data-glide-row
        >
          <.badge color={if state == "Open", do: "info", else: "success"}>{state}</.badge> {title}
        </button>
      </:list>
    </.sidebar_nav>
  </div>
  """

  example :links, "Only links", "Without a workspace and a list.", ~S"""
  <.sidebar_nav id="links" label="Components" collapsible={false}>
    <:item label="Prompt bar" navigate="/components/prompt-bar"><.icon name="pencil-square" /></:item>
    <:item label="Sidebar nav" navigate="/components/sidebar-nav" active>
      <.icon name="view-columns" />
    </:item>
    <:item label="Search" navigate="/components/search" count={3}><.icon name="magnifying-glass" /></:item>
  </.sidebar_nav>
  """

  @keyboard [
    {["Tab"], "Goes through the rows. What is folded or closed is skipped."},
    {["Esc"], "Closes the search and shows all rows again."}
  ]
  @accessibility [
    "The row that is open is marked with aria-current.",
    "Folded to its icons, every row keeps its name."
  ]

  def init(socket) do
    assign(socket,
      tickets: [
        {"Open", "Freezer 2 is warm"},
        {"Done", "New cone supplier"},
        {"Open", "Peach order"}
      ]
    )
  end

  def handle_event("go", %{"to" => to}, socket),
    do: {:noreply, play(socket, :sidebar, [{0, at: to}, {1, []}])}

  def handle_event("new", _params, socket),
    do: {:noreply, play(socket, :sidebar, [{0, at: nil}, {1, []}])}
end
