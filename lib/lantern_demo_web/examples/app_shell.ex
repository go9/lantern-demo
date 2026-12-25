defmodule LanternDemoWeb.Examples.AppShell do
  @moduledoc false
  use LanternDemoWeb.Site.Example, framed: [:shell, :page]

  example :shell,
          "Bar, sidebar and page",
          "The frame of an app. It folds to icons, also with ⌘B, and on a phone it becomes a drawer. The example runs in its own frame.",
          ~S"""
          <.app_shell id="acme" toggle_key="b">
            <:brand>Acme Restaurant Group</:brand>
            <:header><.badge :if={@page == "Reports"} color="warning">Test data</.badge></:header>
            <:actions><.button size="sm" phx-click="new-ticket">New ticket</.button></:actions>
            <:sidebar_header>
              <.popover id="team">
                <.nav_item label={@team}>
                  <:leading><.avatar size="xs" shape="square" initials={String.first(@team)} /></:leading>
                  <:trailing><.icon name="chevron-up-down" /></:trailing>
                </.nav_item>
                <:content>
                  <.search id="teams" label="Find a team" placeholder="Find a team" on_select="team">
                    <:result :for={team <- ~w(Bakery Kitchen Shop)} value={team}>{team}</:result>
                  </.search>
                </:content>
              </.popover>
            </:sidebar_header>
            <:sidebar>
              <.nav_group label="Workspace">
                <.nav_item
                  :for={
                    {page, icon} <- [{"Projects", "folder"}, {"Inbox", "inbox"}, {"Reports", "chart-bar"}]
                  }
                  label={page}
                  icon={icon}
                  active={page == @page}
                  badge={if page == "Inbox", do: 3}
                  badge_color="danger"
                  phx-click="page"
                  phx-value-name={page}
                />
              </.nav_group>
            </:sidebar>
            <:sidebar_footer>
              <.dropdown id="account" placement="top-start">
                <:toggle>
                  <.nav_item label="Priya Shah" description="priya@example.com">
                    <:leading><.avatar size="sm" initials="PS" /></:leading>
                  </.nav_item>
                </:toggle>
                <.dropdown_button phx-click="sign-out">Sign out</.dropdown_button>
              </.dropdown>
            </:sidebar_footer>
            <h2>{@page}</h2>
          </.app_shell>
          """

  example :groups, "Groups that open", "This site's sidebar is made of these.", ~S"""
  <nav aria-label="Settings" style="max-width: 240px">
    <.nav_item label="Team" icon="folder" open>
      <:subnav>
        <.nav_item label="People" href="#example-groups" active />
        <.nav_item label="Roles" href="#example-groups" badge="3" />
      </:subnav>
    </.nav_item>
    <.nav_item label="Billing" icon="document">
      <:subnav><.nav_item label="Invoices" href="#example-groups" /></:subnav>
    </.nav_item>
  </nav>
  """

  example :page,
          "Header of a page",
          "Title, path and actions. The actions fold into a menu when there is no room.",
          ~S"""
          <.page_shell
            id="website"
            title="Website"
            breadcrumbs={[%{label: "Projects", navigate: "/components"}]}
            actions={[
              %{id: "deploy", label: "Deploy", "phx-click": "deploy"},
              %{id: "settings", label: "Settings", "phx-click": "settings"}
            ]}
          >
            Last deploy 2 hours ago.
          </.page_shell>
          """

  example :stack, "Even space", "A stack puts the same space between its children.", ~S"""
  <.stack gap="sm">
    <.card>One</.card>
    <.card>Two</.card>
    <.card>Three</.card>
  </.stack>
  """

  def init(socket), do: assign(socket, page: "Projects", team: "Bakery")
  def handle_event("team", %{"value" => team}, socket), do: {:noreply, assign(socket, team: team)}
  def handle_event("page", %{"name" => name}, socket), do: {:noreply, assign(socket, page: name)}
end
