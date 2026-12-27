defmodule LanternDemoWeb.LooksLive do
  @moduledoc """
  Whole app pages made of plain Lantern parts, at `/looks/:page`. `?look=` picks the preset
  they wear, so two presets can be put side by side.
  """
  use Phoenix.LiveView
  use LanternUI

  @looks [
    {"beautiful", "Beautiful"},
    {"ember", "Ember"},
    {"lantern", "Lantern"},
    {"shadcn", "shadcn"}
  ]
  @pages [
    {"overview", "Overview", "squares-2x2"},
    {"projects", "Projects", "folder"},
    {"requests", "Requests", "inbox"},
    {"settings", "Settings", "adjustments-horizontal"}
  ]
  @projects [
    %{
      name: "Checkout",
      repo: "acme/checkout",
      status: "Live",
      open: 14,
      owner: "Priya Shah",
      updated: "2m ago"
    },
    %{
      name: "Design system",
      repo: "acme/ui",
      status: "Live",
      open: 6,
      owner: "Tom Becker",
      updated: "1h ago"
    },
    %{
      name: "Mobile app",
      repo: "acme/mobile",
      status: "Review",
      open: 23,
      owner: "Ana Costa",
      updated: "3h ago"
    },
    %{
      name: "Payments",
      repo: "acme/payments",
      status: "Failing",
      open: 9,
      owner: "Priya Shah",
      updated: "5h ago"
    },
    %{
      name: "Search",
      repo: "acme/search",
      status: "Live",
      open: 2,
      owner: "Leo Martin",
      updated: "1d ago"
    },
    %{
      name: "Warehouse",
      repo: "acme/warehouse",
      status: "Paused",
      open: 0,
      owner: "Ana Costa",
      updated: "2w ago"
    },
    %{
      name: "Website",
      repo: "acme/website",
      status: "Live",
      open: 11,
      owner: "Tom Becker",
      updated: "3w ago"
    }
  ]

  def mount(_params, _session, socket) do
    {:ok, socket |> assign(looks: @looks, pages: @pages, query: "") |> workspace(%{}, false)}
  end

  def handle_params(params, _uri, socket) do
    {page, title, _icon} = List.keyfind(@pages, params["page"], 0, hd(@pages))
    {look, _name} = List.keyfind(@looks, params["look"], 0, hd(@looks))

    {:noreply,
     assign(socket, page: page, title: title, look: look, page_title: "#{title} · Looks")}
  end

  def handle_event("search", %{"query" => query}, socket),
    do: {:noreply, assign(socket, query: query)}

  def handle_event("edit", %{"workspace" => params}, socket),
    do: {:noreply, workspace(socket, params, true)}

  def handle_event("save", %{"workspace" => params}, socket),
    do: {:noreply, workspace(socket, params, false)}

  defp workspace(socket, params, dirty) do
    params =
      Map.merge(
        %{"name" => "Acme", "region" => "Frankfurt", "about" => "", "digest" => "true"},
        params
      )

    assign(socket, form: to_form(params, as: :workspace), dirty: dirty)
  end

  def render(assigns) do
    ~H"""
    <%!-- The beautiful preset asks for Inter first, and ember for Archivo. --%>
    <style>
      @font-face { font-family: Inter; font-weight: 100 900; font-display: swap; src: url("/fonts/inter.woff2") format("woff2"); }
      @font-face { font-family: Archivo; font-weight: 100 900; font-display: swap; src: url("/fonts/archivo.woff2") format("woff2"); }
    </style>
    <div data-lantern-theme={if @look != "lantern", do: @look}>
      <.app_shell id="looks" compact>
        <:brand><.icon name="sparkles" /> <span class="lui-brand-name">Acme</span></:brand>
        <:header>
          <.breadcrumb items={[%{label: "Acme", path: to("overview", @look)}, %{label: @title}]} />
        </:header>
        <:actions>
          <.dropdown id="look" placement="bottom-end">
            <:toggle>
              <.button variant="ghost" size="icon-sm" label="Look">
                <.icon name="ellipsis-horizontal" />
              </.button>
            </:toggle>
            <.dropdown_header>Look</.dropdown_header>
            <.dropdown_link :for={{look, name} <- @looks} patch={to(@page, look)}>
              {name} <.icon :if={look == @look} name="check" /><span :if={look == @look} class="lui-sr-only">, current</span>
            </.dropdown_link>
            <.dropdown_separator />
            <.dropdown_button data-theme-toggle>Light or dark</.dropdown_button>
          </.dropdown>
          <.button variant="solid" size="sm" phx-click={LanternUI.open("new-project")}>
            <.icon name="plus" /> New
          </.button>
        </:actions>
        <:sidebar>
          <.nav_group label="Workspace">
            <.nav_item
              :for={{page, name, icon} <- @pages}
              label={name}
              icon={icon}
              patch={to(page, @look)}
              active={page == @page}
              badge={if page == "projects", do: length(projects(""))}
            />
          </.nav_group>
        </:sidebar>
        <:sidebar_footer>
          <.nav_link label="All components" icon="arrow-right" href="/components" />
        </:sidebar_footer>
        <h1 class="lui-sr-only">{@title}</h1>
        <.page {assigns} />
      </.app_shell>

      <.modal id="new-project" title="New project">
        <form phx-submit={LanternUI.close("new-project")}>
          <.stack>
            <.input name="name" value="" label="Name" placeholder="Website" />
            <.select name="owner" value="Priya Shah" label="Owner" options={owners()} />
            <.checkbox name="private" label="Only people I invite can see it" checked />
            <.form_actions>
              <.button variant="outline" phx-click={LanternUI.close("new-project")}>Cancel</.button>
              <.button variant="solid" type="submit">Create project</.button>
            </.form_actions>
          </.stack>
        </form>
      </.modal>
    </div>
    """
  end

  defp page(%{page: "overview"} = assigns) do
    ~H"""
    <.stack gap="lg">
      <.card_grid>
        <.card title="Open" description="Across all projects">
          <strong>65</strong>
        </.card>
        <.card title="Closed this week" description="12 more than last week">
          <strong>38</strong>
        </.card>
        <.card title="Needs an answer" description="Oldest from yesterday">
          <strong>3</strong>
        </.card>
      </.card_grid>
      <.alert color="warning" title="Payments is failing">
        The last two builds stopped at the same test.
      </.alert>
      <.card title="Failing build" description="Payments, 5 hours ago">
        <:actions><.button size="xs" variant="outline">Run again</.button></:actions>
        <.progress value={62} label="Tests, 62 of 100" />
        <:footer>Started by Priya Shah <.button size="xs" variant="ghost">See the log</.button></:footer>
      </.card>
    </.stack>
    """
  end

  defp page(%{page: "projects"} = assigns) do
    assigns = assign(assigns, projects: projects(assigns.query))

    ~H"""
    <.stack>
      <form id="search" phx-change="search" phx-submit="search" role="search" style="max-width: 14rem">
        <.input size="sm" name="query" value={@query} aria-label="Search projects" placeholder="Search projects" />
      </form>
      <.empty_state :if={@projects == []} title="No project has that name" />
      <.table :if={@projects != []}>
        <.table_head>
          <:col>Project</:col>
          <:col>Repository</:col>
          <:col>Status</:col>
          <:col numeric>Open</:col>
          <:col>Owner</:col>
          <:col numeric>Updated</:col>
          <:col><span class="lui-sr-only">Actions</span></:col>
        </.table_head>
        <.table_body>
          <.table_row :for={project <- @projects}>
            <:cell>{project.name}</:cell>
            <:cell><span class="quiet">{project.repo}</span></:cell>
            <:cell><.badge color={status_color(project.status)}>{project.status}</.badge></:cell>
            <:cell numeric>{project.open}</:cell>
            <:cell>{project.owner}</:cell>
            <:cell numeric><span class="quiet">{project.updated}</span></:cell>
            <:cell numeric>
              <.dropdown id={"menu-#{project.name}"} placement="bottom-end">
                <:toggle>
                  <.button size="icon-xs" variant="ghost" label={"Actions for #{project.name}"}>
                    <.icon name="ellipsis-horizontal" />
                  </.button>
                </:toggle>
                <.dropdown_button><.icon name="pencil-square" /> Rename</.dropdown_button>
                <.dropdown_button><.icon name="clock" /> Pause</.dropdown_button>
                <.dropdown_separator />
                <.dropdown_button color="danger"><.icon name="trash" /> Delete</.dropdown_button>
              </.dropdown>
            </:cell>
          </.table_row>
        </.table_body>
      </.table>
    </.stack>
    """
  end

  defp page(%{page: "requests"} = assigns) do
    ~H"""
    <.empty_state title="No requests" icon="inbox">
      Requests from customers land here.
      <:actions><.button variant="outline">Share the form</.button></:actions>
    </.empty_state>
    """
  end

  defp page(%{page: "settings"} = assigns) do
    ~H"""
    <h2 class="lui-sr-only">General</h2>
    <.stack gap="lg" class="app-narrow">
      <.settings_form
        for={@form}
        id="workspace"
        title="Workspace"
        description="Everyone in Acme sees this."
        dirty={@dirty}
        phx-change="edit"
        phx-submit="save"
      >
        <.input field={@form[:name]} label="Name" />
        <.select field={@form[:region]} label="Region" options={~w(Frankfurt London Virginia)} />
        <.textarea field={@form[:about]} label="About" placeholder="What the team works on" />
        <.switch field={@form[:digest]} label="Weekly summary by email" />
      </.settings_form>
      <.danger_zone>
        <.danger_zone_item title="Delete the workspace" description="Its seven projects are gone for good.">
          <:actions><.button variant="outline" color="danger">Delete</.button></:actions>
        </.danger_zone_item>
      </.danger_zone>
    </.stack>
    """
  end

  defp to(page, look), do: "/looks/#{page}?look=#{look}"
  defp owners, do: @projects |> Enum.map(& &1.owner) |> Enum.uniq()

  defp projects(query),
    do: Enum.filter(@projects, &(String.downcase(&1.name) =~ String.downcase(query)))

  defp status_color("Live"), do: "success"
  defp status_color("Review"), do: "info"
  defp status_color("Failing"), do: "danger"
  defp status_color("Paused"), do: "neutral"
end
