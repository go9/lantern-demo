defmodule LanternDemoWeb.BlocksLive do
  @moduledoc """
  The lantern-ui page blocks, live.

  HEEx is copied from `test/support/blocks/*.html.heex` at the pinned
  lantern-ui ref (see `docs/recipes.md` there), with the fixture assigns
  copied below and wired to real LiveView state where trivial: the list
  block filters/searches/paginates through the URL (the data_table's own
  chrome), the dashboard chips filter activity, the detail panel toggles,
  and the form/settings/login/destructive blocks answer their buttons
  (validation errors or demo toasts — nothing leaves the browser).
  """
  use Phoenix.LiveView
  use LanternUI

  alias LanternDemoWeb.BlocksLive.Samples
  alias LanternDemoWeb.Site.Shell
  alias Phoenix.LiveView.JS

  @blocks ~w(app-shell dashboard list detail settings form editor requests login destructive)

  @labels %{
    "app-shell" => "App shell",
    "dashboard" => "Dashboard",
    "list" => "List",
    "detail" => "Detail with a side panel",
    "settings" => "Settings",
    "form" => "Form",
    "editor" => "Editor",
    "requests" => "Request log",
    "login" => "Login",
    "destructive" => "Destructive flow"
  }

  def mount(_params, _session, socket) do
    {:ok,
     socket
     |> assign(:page_title, "Blocks — lantern-ui")
     |> assign(:labels, @labels)
     |> assign(:block, "dashboard")
     |> assign(:activity_filter, "all")
     |> assign(:panel_open, true)
     |> assign(:confirm_open, false)
     |> assign(:ticket_form, %{"title" => "", "body" => "", "status" => ""})
     |> assign(:ticket_errors, %{})
     |> assign_fixtures()}
  end

  def handle_params(%{"name" => name} = params, _uri, socket) when name in @blocks do
    socket =
      socket
      |> assign(:block, name)
      |> assign(:page_title, "#{Map.fetch!(@labels, name)} block — lantern-ui")

    socket =
      case name do
        "list" ->
          socket
          |> assign(:list_params, Map.drop(params, ["name"]))
          |> assign_list(socket.assigns.tickets)

        "requests" ->
          assign_requests(socket, Map.drop(params, ["name"]))

        "editor" ->
          version =
            Enum.find(socket.assigns.versions, &(to_string(&1.number) == params["version"]))

          assign(socket, :version, version)

        _ ->
          socket
      end

    {:noreply, socket}
  end

  def handle_params(_params, _uri, socket) do
    {:noreply, push_navigate(socket, to: "/blocks/dashboard")}
  end

  # ── list block: the data_table's chrome (filter/search/pagination) drives
  # the URL; honor its Flop-ish params server-side. ──

  defp assign_list(socket, tickets) do
    params = Map.get(socket.assigns, :list_params, %{})
    {rows, meta} = filter_table(tickets, params)
    assign(socket, list_rows: rows, list_meta: meta)
  end

  defp filter_table(tickets, params) do
    filters =
      params
      |> Map.get("filters", %{})
      |> Map.values()
      |> Enum.filter(&is_map/1)

    status =
      Enum.find_value(filters, fn
        %{"field" => "status", "value" => v} when v not in [nil, ""] -> v
        _ -> nil
      end)

    query =
      Enum.find_value(filters, fn
        %{"field" => "title", "value" => v} when v not in [nil, ""] -> v
        _ -> nil
      end)

    rows =
      tickets
      |> then(fn rs ->
        if status, do: Enum.filter(rs, &(&1.status == status)), else: rs
      end)
      |> then(fn rs ->
        if query do
          q = String.downcase(query)
          Enum.filter(rs, &String.contains?(String.downcase(&1.title), q))
        else
          rs
        end
      end)

    page = parse_int(params["page"], 1)
    page_size = parse_int(params["page_size"], 10)
    total = length(rows)
    total_pages = max(1, ceil(total / page_size))
    page = min(max(page, 1), total_pages)

    meta = %{
      params: params,
      current_page: page,
      total_pages: total_pages,
      page_size: page_size,
      total_count: total
    }

    {Enum.slice(rows, (page - 1) * page_size, page_size), meta}
  end

  defp assign_requests(socket, params) do
    all = socket.assigns.all_requests

    filters =
      for {_, %{"field" => field, "value" => value}} <- params["filters"] || %{},
          do: {field, value}

    rows =
      Enum.filter(all, fn request ->
        Enum.all?(filters, fn
          {"failed", "true"} -> request.status >= 400
          {"path", text} -> String.contains?(request.path, text)
          _ -> true
        end)
      end)

    page_size = parse_int(params["page_size"], 25)
    total_pages = max(1, ceil(length(rows) / page_size))
    page = min(parse_int(params["page"], 1), total_pages)

    assign(socket,
      params: params,
      request: Enum.find(all, &(&1.id == params["request"])),
      requests: Enum.slice(rows, (page - 1) * page_size, page_size),
      failed: Enum.count(all, &(&1.status >= 400)),
      requests_meta: %{
        params: params,
        current_page: page,
        total_pages: total_pages,
        page_size: page_size,
        total_count: length(rows)
      }
    )
  end

  defp parse_int(nil, default), do: default

  defp parse_int(value, default) do
    case Integer.parse(to_string(value)) do
      {n, _} when n > 0 -> n
      _ -> default
    end
  end

  # ── dashboard activity chips, destructive confirm, settings, login ──

  def handle_event("filter_activity", %{"status" => status}, socket) do
    {:noreply, assign(socket, :activity_filter, status)}
  end

  def handle_event("open_confirm", _params, socket) do
    {:noreply, assign(socket, :confirm_open, true)}
  end

  def handle_event("close_confirm", _params, socket) do
    {:noreply, assign(socket, :confirm_open, false)}
  end

  def handle_event("confirm_delete", _params, socket) do
    {:noreply,
     socket
     |> assign(:confirm_open, false)
     |> LanternUI.send_toast(:warning, "Nothing was harmed — this is a demo.",
       title: "Deleted (demo)"
     )}
  end

  # ── detail block side panel ──

  def handle_event("toggle_panel", _params, socket) do
    {:noreply, update(socket, :panel_open, &(!&1))}
  end

  # ── settings saves ──

  def handle_event("save_profile", _params, socket) do
    {:noreply,
     LanternUI.send_toast(socket, :success, "Display name and email kept (demo).",
       title: "Profile saved"
     )}
  end

  def handle_event("save_notifications", _params, socket) do
    {:noreply,
     LanternUI.send_toast(socket, :success, "Notification picks kept (demo).",
       title: "Notifications saved"
     )}
  end

  def handle_event("save_appearance", _params, socket) do
    {:noreply,
     LanternUI.send_toast(socket, :success, "Theme and signature kept (demo).",
       title: "Appearance saved"
     )}
  end

  # ── login ──

  def handle_event("demo_login", _params, socket) do
    {:noreply,
     LanternUI.send_toast(socket, :info, "No credentials leave the browser.",
       title: "Demo only — not signed in"
     )}
  end

  def handle_event("demo_sso", _params, socket) do
    {:noreply,
     LanternUI.send_toast(socket, :info, "SSO is not wired in the demo.", title: "Demo only")}
  end

  def handle_event("export", _params, socket),
    do: {:noreply, LanternUI.send_toast(socket, :info, "A real app would send the file now.")}

  def handle_event("retry", _params, socket),
    do:
      {:noreply, LanternUI.send_toast(socket, :error, "Still no answer. Try again in a minute.")}

  # ── new-ticket form: inline errors, toast on success ──

  def handle_event("save_ticket", %{"ticket" => ticket_params}, socket) do
    title = String.trim(Map.get(ticket_params, "title", ""))
    status = Map.get(ticket_params, "status", "")

    errors =
      %{}
      |> then(fn e -> if title == "", do: Map.put(e, "title", ["can't be blank"]), else: e end)
      |> then(fn e -> if status == "", do: Map.put(e, "status", ["can't be blank"]), else: e end)

    if errors == %{} do
      {:noreply,
       socket
       |> assign(:ticket_form, %{"title" => "", "body" => "", "status" => ""})
       |> assign(:ticket_errors, %{})
       |> LanternUI.send_toast(:success, "“#{title}” filed as #242 (demo).",
         title: "Ticket created"
       )}
    else
      {:noreply,
       socket
       |> assign(:ticket_form, ticket_params)
       |> assign(:ticket_errors, errors)}
    end
  end

  # ── editor: the form keeps what people typed while they read an old version ──

  def handle_event("validate_template", %{"template" => params}, socket),
    do: {:noreply, assign(socket, :template_form, to_form(params, as: :template))}

  def handle_event("save_template", %{"template" => params}, socket) do
    [last | _] = versions = socket.assigns.versions

    version = %{number: last.number + 1, saved_at: DateTime.utc_now(), text: params["text"]}

    {:noreply,
     socket
     |> assign(versions: Enum.take([version | versions], 5))
     |> assign(template_form: to_form(params, as: :template))
     |> LanternUI.send_toast(:success, "Saved as version #{version.number}.")}
  end

  def handle_event("restore", %{"number" => number}, socket) do
    version = Enum.find(socket.assigns.versions, &(to_string(&1.number) == number))

    {:noreply,
     socket
     |> assign(
       :template_form,
       to_form(%{socket.assigns.template_form.params | "text" => version.text}, as: :template)
     )
     |> push_patch(to: "/blocks/editor")}
  end

  # ── fixtures (copied from LanternUI.Blocks.fixture_assigns at the pin) ──

  defp filtered_activity(assigns) do
    case assigns.activity_filter do
      "all" -> assigns.activity
      status -> Enum.filter(assigns.activity, &(&1.status == status))
    end
  end

  defp assign_fixtures(socket) do
    assign(socket,
      template: %{name: "Welcome email"},
      template_form: to_form(Samples.template(), as: :template),
      versions: Samples.versions(),
      version: nil,
      all_requests: Samples.requests(),
      shell_crumbs: [
        %{label: "Acme", path: "/"},
        %{label: "Tickets", path: nil}
      ],
      form_crumbs: [
        %{label: "Tickets", path: "/blocks/list"},
        %{label: "New", path: nil}
      ],
      ticket: %{
        title: "Visible progress ring",
        identifier: "#241",
        body: "Show the ring in the list, so 7 of 19 is visible at a glance.",
        status: "in_progress",
        priority: "high",
        tag: "ui",
        completed: 7,
        scope: 19
      },
      tickets: [
        %{
          id: 241,
          title: "Visible progress ring",
          identifier: "#241",
          parent: "Dense primitives",
          href: "/blocks/detail",
          status: "in_progress",
          tag: "ui",
          date: "Sep 3",
          selected: false
        },
        %{
          id: 240,
          title: "Extract eight primitives",
          identifier: "#240",
          parent: nil,
          href: "/blocks/detail",
          status: "todo",
          tag: "ui",
          date: "Sep 2",
          selected: false
        },
        %{
          id: 239,
          title: "Hub dashboard grouping",
          identifier: "#239",
          parent: nil,
          href: "/blocks/detail",
          status: "done",
          tag: "ui",
          date: "Aug 28",
          selected: false
        }
      ],
      list_rows: [],
      list_meta: %{params: %{}, current_page: 1, total_pages: 1, page_size: 10, total_count: 3},
      list_params: %{},
      stats: [
        %{label: "Open tickets", value: "128", description: "+12 this week"},
        %{label: "In progress", value: "34", description: "8 owners"},
        %{label: "Merged today", value: "19", description: "across 4 repos"},
        %{label: "P95 review lag", value: "3.2h", description: "-0.4h vs last week"}
      ],
      series: [
        %{
          label: "Merged",
          points:
            for {count, day} <-
                  Enum.with_index([4, 7, 5, 9, 12, 8, 11, 14, 10, 13, 16, 12, 15, 19]) do
              %{x: Date.add(~D[2026-09-20], day), y: count}
            end
        }
      ],
      activity: [
        %{
          identifier: "#241",
          title: "Visible progress ring",
          href: "/blocks/detail",
          status: "in_progress",
          date: "2h ago"
        },
        %{
          identifier: "#240",
          title: "Extract eight primitives",
          href: "/blocks/detail",
          status: "todo",
          date: "5h ago"
        },
        %{
          identifier: "#239",
          title: "Hub dashboard grouping",
          href: "/blocks/detail",
          status: "done",
          date: "1d ago"
        }
      ]
    )
  end

  # ── render ──

  def render(%{block: "app-shell"} = assigns) do
    ~H"""
    <.theme />
    <.toast_group id="blocks-toasts" flash={@flash} />
    <.app_shell id="demo-app">
      <:brand>
        <.icon name="sparkles" />
        <span class="lui-brand-name">Acme</span>
      </:brand>
      <:header>
        <.badge size="sm" variant="soft">Production</.badge>
      </:header>
      <:actions>
        <.avatar size="sm" initials="AL" />
      </:actions>
      <:sidebar>
        <.nav_group label="Workspace">
          <.nav_item label="Dashboard" icon="chart-bar" navigate="/blocks/dashboard" />
          <.nav_item label="Tickets" icon="document" navigate="/blocks/list" badge={12} active />
          <.nav_item label="Inbox" icon="inbox" navigate="/blocks/list" badge={3} />
        </.nav_group>
        <.nav_group label="Manage">
          <.nav_item label="Projects" icon="folder" navigate="/blocks/detail" />
          <.nav_item label="Settings" icon="adjustments-horizontal" navigate="/blocks/settings" />
        </.nav_group>
      </:sidebar>
      <:sidebar_footer>
        <.nav_link label="Documentation" icon="globe-alt" href="/components" />
      </:sidebar_footer>
      <div class="blocks-topbar">
        <.link navigate="/components" class="blocks-topbar-back">← Components</.link>
        <span class="blocks-topbar-title">App shell block — the chrome on this page is the recipe</span>
        <.button variant="ghost" size="sm" data-theme-toggle>Theme</.button>
      </div>
      <.page_shell
        id="tickets-shell"
        layout="strip"
        title="Tickets"
        home="/"
        breadcrumbs={[%{label: "Acme", navigate: "/"}]}
        actions={[
          %{id: "new", label: "New ticket", icon: "plus", priority: 10, navigate: "/blocks/form"}
        ]}
      >
        <.card title="Getting started" description="Three steps to a finished page.">
          <p style="margin: 0;">
            Pick a block from the recipe index, swap the fixture assigns for the host LiveView assigns, and ship.
          </p>
        </.card>
      </.page_shell>
    </.app_shell>
    <style>
      .blocks-topbar { position: sticky; top: 0; z-index: 10; display: flex; align-items: center;
        gap: 0.75rem; margin: 0 calc(-1 * var(--lui-page-gutter)) 1.25rem; padding: 0.5rem var(--lui-page-gutter);
        background: var(--lantern-surface); border-bottom: 1px solid var(--lantern-border); }
      .blocks-topbar-back { font-size: 0.82rem; font-weight: 600; text-decoration: none;
        color: var(--lantern-fg-muted); }
      .blocks-topbar-back:hover { color: var(--lantern-fg); }
      .blocks-topbar-title { font-size: 0.82rem; color: var(--lantern-fg-muted); flex: 1; }
    </style>
    """
  end

  def render(assigns) do
    ~H"""
    <Shell.shell current={"/blocks/#{@block}"}>
      <.toast_group id="blocks-toasts" flash={@flash} />
      <h1 :if={@block in ["list", "form"]} class="lui-sr-only">{Map.fetch!(@labels, @block)} block</h1>
      <article :if={@block == "dashboard"}>
        <.page_shell
          id="dashboard-shell"
          title="Dashboard"
          actions={[
            %{id: "export", label: "Export", icon: "arrow-down-tray", priority: 1, "phx-click": "export"},
            %{id: "new", label: "New ticket", icon: "plus", priority: 10, navigate: "/blocks/form"}
          ]}
        >
          <.stack gap="lg" style="max-width: 1120px; margin: 0 auto;">
            <.stat_grid>
              <:stat :for={stat <- @stats} label={stat.label} value={stat.value} description={stat.description} />
            </.stat_grid>
            <.card title="Merged per day" description="Last 14 days across 4 repos.">
              <.time_series_chart
                id="dashboard-merged"
                type="area"
                series={@series}
                height={220}
                aria_label="Merged tickets per day"
              />
            </.card>
            <.card flush title="Recent activity" description="Latest updates, most recent first.">
              <:actions>
                <div class="row">
                  <.button
                    :for={s <- ~w(all in_progress todo done)}
                    size="sm"
                    variant={if @activity_filter == s, do: "solid", else: "outline"}
                    phx-click="filter_activity"
                    phx-value-status={s}
                  >
                    {s |> String.replace("_", " ") |> String.capitalize()}
                  </.button>
                </div>
              </:actions>
              <.list_row
                :for={item <- filtered_activity(assigns)}
                identifier={item.identifier}
                title={item.title}
                navigate={item.href}
              >
                <:leading><.status_glyph status={item.status} /></:leading>
                <:trailing>{item.date}</:trailing>
              </.list_row>
            </.card>
          </.stack>
        </.page_shell>
      </article>

      <article :if={@block == "list"}>
        <div style="max-width: 1120px; margin: 0 auto;">
          <.stack gap="lg">
            <.breadcrumb_bar id="tickets-crumb">
              <.breadcrumb home="/" items={@shell_crumbs} />
              <:actions label="New ticket" navigate="/blocks/form">
                <.button size="sm" variant="solid" navigate="/blocks/form">New ticket</.button>
              </:actions>
            </.breadcrumb_bar>
            <div style="height: 640px; display: flex; flex-direction: column;">
              <.data_table
                id="tickets"
                rows={@list_rows}
                meta={@list_meta}
                path="/blocks/list"
                fill
                views={["list"]}
                search_field={:title}
                row_navigate={& &1.href}
                data-lantern-list-nav
              >
                <:tab label="All" count={24} />
                <:tab label="In progress" count={9} filters={[%{field: "status", value: "in_progress"}]} />
                <:tab label="To do" count={11} filters={[%{field: "status", value: "todo"}]} />
                <:tab label="Done" count={4} filters={[%{field: "status", value: "done"}]} />
                <:filter
                  field={:status}
                  label="Status"
                  options={[
                    {"In progress (9)", "in_progress"},
                    {"To do (11)", "todo"},
                    {"Done (4)", "done"}
                  ]}
                  prompt="All statuses"
                />
                <:list_item :let={ticket}>
                  <.list_row
                    identifier={ticket.identifier}
                    title={ticket.title}
                    parent={ticket.parent}
                    selected={ticket.selected}
                    data-lantern-list-item
                  >
                    <:leading>
                      <.status_glyph status={ticket.status} />
                      <span class="lui-list-row-status">
                        {String.replace(ticket.status, "_", " ")}
                      </span>
                    </:leading>
                    <:meta>
                      <.badge size="sm">{ticket.tag}</.badge>
                    </:meta>
                    <:trailing>{ticket.date}</:trailing>
                  </.list_row>
                </:list_item>
                <:empty>
                  <.empty_state icon="document" title="No tickets match">
                    Try a different search, or create the first ticket.
                    <:actions>
                      <.button size="sm" variant="solid" navigate="/blocks/form">New ticket</.button>
                    </:actions>
                  </.empty_state>
                </:empty>
              </.data_table>
            </div>
          </.stack>
        </div>
      </article>

      <article :if={@block == "detail"}>
        <.page_shell
          id="ticket-shell"
          title={@ticket.title}
          home="/"
          breadcrumbs={[%{label: "Tickets", navigate: "/blocks/list"}]}
          actions={[
            %{id: "edit", label: "Edit", icon: "pencil-square", priority: 10, navigate: "/blocks/form"}
          ]}
        >
          <.stack gap="lg" style="max-width: 1120px; margin: 0 auto;">
            <div style="display: flex; gap: 1.25rem; align-items: flex-start;">
              <.card title="Description" description={@ticket.identifier} style="flex: 1; min-width: 0;">
                <:actions>
                  <.button
                    id="ticket-panel-toggle"
                    size="icon-sm"
                    variant="outline"
                    label="Properties"
                    pressed={@panel_open}
                    aria-controls="ticket-panel"
                    phx-click="toggle_panel"
                  >
                    <.icon name="view-columns" />
                  </.button>
                </:actions>
                {@ticket.body}
                <:footer>
                  <.progress
                    shape="ring"
                    value={@ticket.completed}
                    max={@ticket.scope}
                    size="sm"
                    label="Completion"
                  >
                    {@ticket.completed} / {@ticket.scope}
                  </.progress>
                </:footer>
              </.card>
              <.side_panel id="ticket-panel" open={@panel_open} aria-label="Ticket properties">
                  <.side_panel_section title="Properties">
                    <.description_list layout="dense">
                      <:item label="Status">
                        <.status_glyph status={@ticket.status} /> in progress
                      </:item>
                      <:item label="Priority">
                        <.priority_glyph priority={@ticket.priority} /> high
                      </:item>
                      <:item label="Tags">
                        <.badge size="sm">{@ticket.tag}</.badge>
                      </:item>
                    </.description_list>
                  </.side_panel_section>
                  <.side_panel_section title="People">
                    <.description_list layout="dense">
                      <:item label="Owner">Ada Lovelace</:item>
                      <:item label="Reviewer">Grace Hopper</:item>
                    </.description_list>
                  </.side_panel_section>
              </.side_panel>
            </div>
          </.stack>
        </.page_shell>
      </article>

      <article :if={@block == "settings"}>
        <.page_shell id="settings-shell" title="Settings">
          <.stack gap="lg" style="max-width: 760px; margin: 0 auto;">
            <.card title="Profile" description="How your name appears on tickets and reviews.">
              <.stack gap="md">
                <.input id="settings-name" name="name" label="Display name" value="Ada Lovelace" />
                <.input
                  id="settings-email"
                  name="email"
                  type="email"
                  label="Email"
                  value="ada@acme.test"
                  help_text="Receipts and review requests land here."
                />
              </.stack>
              <:footer>
                <span>Saved 2m ago</span>
                <.button size="sm" variant="solid" phx-click="save_profile">Save profile</.button>
              </:footer>
            </.card>
            <.card title="Notifications" description="Pick which pings are worth interrupting you.">
              <.stack gap="sm">
                <.switch id="settings-mentions" name="mentions" label="Mentions" checked value="true" />
                <.switch
                  id="settings-review"
                  name="review_requests"
                  label="Review requests"
                  checked
                  value="true"
                />
                <.switch id="settings-weekly" name="weekly_digest" label="Weekly digest" value="false" />
              </.stack>
              <:footer>
                <span>Saved 1h ago</span>
                <.button size="sm" variant="solid" phx-click="save_notifications">Save notifications</.button>
              </:footer>
            </.card>
            <.card title="Appearance" description="Density and theme for this workspace.">
              <.stack gap="md">
                <.select
                  native
                  id="settings-theme"
                  name="theme"
                  label="Theme"
                  options={[{"System", "system"}, {"Light", "light"}, {"Dark", "dark"}]}
                  value="system"
                  prompt="Pick a theme"
                />
                <.textarea
                  id="settings-signature"
                  name="signature"
                  label="Review signature"
                  value="Ship it."
                  help_text="Appended to approvals you write."
                />
              </.stack>
              <:footer>
                <span>Saved yesterday</span>
                <.button size="sm" variant="solid" phx-click="save_appearance">Save appearance</.button>
              </:footer>
            </.card>
          </.stack>
        </.page_shell>
      </article>

      <article :if={@block == "form"}>
        <div style="max-width: 760px; margin: 0 auto;">
          <.stack gap="lg">
            <.breadcrumb_bar id="ticket-new-crumb">
              <.breadcrumb home="/" items={@form_crumbs} />
            </.breadcrumb_bar>
            <.card title="New ticket" description="Small, sharp titles get picked up fastest.">
              <form phx-submit="save_ticket" id="ticket-form" style="display: contents;">
                <.stack gap="md">
                  <.alert
                    :if={@ticket_errors != %{}}
                    color="danger"
                    title="2 problems need attention"
                  >
                    Title can't be blank. Pick a status so the ticket lands in the right list.
                  </.alert>
                  <.input
                    id="ticket-title"
                    name="ticket[title]"
                    label="Title"
                    placeholder="Visible progress ring"
                    value={@ticket_form["title"]}
                    errors={Map.get(@ticket_errors, "title", [])}
                  />
                  <.textarea
                    id="ticket-body"
                    name="ticket[body]"
                    label="Description"
                    placeholder="What changes, and how will the reviewer see it?"
                    value={@ticket_form["body"]}
                    help_text="Markdown welcome. Screenshots beat paragraphs."
                  />
                  <.select
                    native
                    id="ticket-status"
                    name="ticket[status]"
                    label="Status"
                    options={[{"To do", "todo"}, {"In progress", "in_progress"}, {"Done", "done"}]}
                    value={@ticket_form["status"]}
                    prompt="Pick a status"
                    errors={Map.get(@ticket_errors, "status", [])}
                  />
                </.stack>
              </form>
              <:footer>
                <.button size="sm" variant="ghost" navigate="/blocks/list">Cancel</.button>
                <.button size="sm" variant="solid" type="submit" form="ticket-form">Create ticket</.button>
              </:footer>
            </.card>
          </.stack>
        </div>
      </article>

      <article :if={@block == "editor"}>
        <.page_shell
          id="template-page"
          title={@template.name}
          breadcrumbs={[%{label: "Templates", navigate: "/blocks/list"}]}
        >
          <.form for={@template_form} id="template-form" phx-change="validate_template" phx-submit="save_template">
            <.detail_layout>
              <.alert :if={@version} color="info" title={"You are reading version #{@version.number}"}>
                <:actions>
                  <.button
                    size="sm"
                    phx-click={JS.focus(to: "#versions [aria-current]") |> JS.push("restore")}
                    phx-value-number={@version.number}
                    data-confirm={
                      @template_form[:text].value != hd(@versions).text &&
                        "This replaces what you have not saved. Go on?"
                    }
                  >
                    Use this text
                  </.button>
                  <.button
                    size="sm"
                    variant="ghost"
                    phx-click={JS.focus(to: "#versions [aria-current]") |> JS.patch("/blocks/editor")}
                  >
                    Back to your text
                  </.button>
                </:actions>
              </.alert>
              <.textarea
                :if={@version}
                id="version-text"
                label="Text"
                value={@version.text}
                readonly
                rows={16}
                max_rows={200}
              />
              <.textarea
                :if={!@version}
                field={@template_form[:text]}
                label="Text"
                rows={16}
                max_rows={200}
              />
              <:rail>
                <.page_section id="settings" title="Settings">
                  <.form_group>
                    <.input
                      field={@template_form[:subject]}
                      label="Subject"
                      disabled={@version != nil}
                    />
                    <.select
                      field={@template_form[:audience]}
                      label="Send to"
                      options={["New customers", "Everyone"]}
                      disabled={@version != nil}
                    />
                  </.form_group>
                  <.button variant="solid" disabled={@version != nil}>Save</.button>
                </.page_section>
                <.page_section id="versions" title="Versions">
                  <.list_rows label="Versions">
                    <.list_row
                      :for={version <- @versions}
                      title={"Version #{version.number}"}
                      patch={"/blocks/editor?version=#{version.number}"}
                      selected={version == @version}
                    >
                      <:trailing><.relative_time datetime={version.saved_at} format="short" /></:trailing>
                    </.list_row>
                  </.list_rows>
                </.page_section>
              </:rail>
            </.detail_layout>
          </.form>
        </.page_shell>
      </article>

      <article :if={@block == "requests"}>
        <.page_shell id="requests-page" title="Requests">
          <div style="display: flex; gap: 1rem; height: 40rem;">
            <.data_table
              id="requests"
              rows={@requests}
              meta={@requests_meta}
              path="/blocks/requests"
              fill
              flush
              density="compact"
              search_field={:path}
              row_patch={&"/blocks/requests?#{Plug.Conn.Query.encode(Map.put(@params, "request", &1.id))}"}
              current_id={@request && @request.id}
              data-lantern-list-nav
            >
              <:tab label="All" />
              <:tab label="Failed" count={@failed} filters={[%{field: "failed", value: "true"}]} />
              <:col :let={request} label="Request" truncate>{request.method} {request.path}</:col>
              <:col :let={request} label="Status">
                <.badge color={if request.status < 400, do: "success", else: "danger"}>
                  {request.status}
                </.badge>
              </:col>
              <:col :let={request} label="Duration" numeric hide_below="sm">{request.duration} ms</:col>
              <:col :let={request} label="Time" numeric>
                <.relative_time datetime={request.at} format="time" />
              </:col>
              <:empty>
                <.empty_state kind="no_match" title="No requests match">
                  <:actions><.button patch="/blocks/requests">Clear filters</.button></:actions>
                </.empty_state>
              </:empty>
            </.data_table>
            <.side_panel id="request" open={@request != nil} aria-label="Request" style="width: 26rem;">
              <.side_panel_section :if={@request}>
                <.page_section title={"#{@request.method} #{@request.path}"}>
                  <:actions>
                    <.button
                      size="icon-sm"
                      variant="ghost"
                      label="Close"
                      phx-click={
                        JS.focus(to: "#requests tr[aria-current]")
                        |> JS.patch("/blocks/requests?#{Plug.Conn.Query.encode(Map.delete(@params, "request"))}")
                      }
                    >
                      <.icon name="x-mark" />
                    </.button>
                  </:actions>
                  <.description_list layout="dense">
                    <:item label="Status">{@request.status}</:item>
                    <:item label="Time"><.relative_time datetime={@request.at} format="full" /></:item>
                    <:item label="Duration">{@request.duration} ms</:item>
                    <:item label="Request ID">{@request.id}</:item>
                    <:item label="Key">{@request.key}</:item>
                  </.description_list>
                </.page_section>
              </.side_panel_section>
              <.log_view :if={@request} id={"response-#{@request.id}"} label="Response" wrap copy>
                <.log_line :for={line <- @request.response} text={line} />
                <:empty>No content</:empty>
              </.log_view>
            </.side_panel>
          </div>
        </.page_shell>
      </article>

      <article :if={@block == "login"}>
        <div style="max-width: 400px; margin: 3rem auto 0;">
          <.card title="Welcome back" description="Sign in to your workspace.">
            <.stack gap="md">
              <div style="display: flex; align-items: center; gap: 0.5rem;">
                <.icon name="sparkles" />
                <span class="lui-brand-name">Acme</span>
              </div>
              <.input
                id="login-email"
                name="email"
                type="email"
                label="Email"
                placeholder="ada@acme.test"
                autocomplete="email"
              />
              <.input
                id="login-password"
                name="password"
                type="password"
                label="Password"
                placeholder="••••••••"
                autocomplete="current-password"
                errors={["is incorrect — try again or reset it"]}
              />
              <.button variant="solid" style="width: 100%;" phx-click="demo_login">Sign in</.button>
              <.separator text="or continue with" />
              <.button variant="outline" style="width: 100%;" phx-click="demo_sso">Continue with SSO</.button>
            </.stack>
            <:footer>No account yet? Ask your workspace admin for an invite.</:footer>
          </.card>
        </div>
      </article>

      <article :if={@block == "destructive"}>
        <.page_shell id="danger-shell" title="Danger zone">
          <.stack gap="lg" style="max-width: 1120px; margin: 0 auto;">
            <.card
              title="Delete workspace"
              description="Removes every ticket, inbox item, and invite. This cannot be undone."
            >
              <.button variant="solid" color="danger" phx-click="open_confirm">Delete workspace…</.button>
            </.card>
            <.alert_dialog id="delete-workspace" open={@confirm_open}>
              <:title>Delete this workspace?</:title>
              <:description>
                Every ticket, inbox item, and invite goes with it. Type the workspace name to confirm.
              </:description>
              <:cancel><.button variant="outline" phx-click="close_confirm">Cancel</.button></:cancel>
              <:actions><.button variant="solid" color="danger" phx-click="confirm_delete">Delete workspace</.button></:actions>
            </.alert_dialog>
            <.card_grid min="16rem">
              <.card title="Empty">
                <.empty_state icon="document" title="No tickets yet">
                  Create the first one to get the list going.
                  <:actions><.button size="sm" variant="solid" navigate="/blocks/form">New ticket</.button></:actions>
                </.empty_state>
              </.card>
              <.card title="Loading">
                <.stack gap="sm">
                  <.loading label="Loading tickets…" />
                  <.skeleton style="height: 0.875rem;" />
                  <.skeleton style="height: 0.875rem; width: 62%;" />
                </.stack>
              </.card>
              <.card title="Error">
                <.stack gap="sm">
                  <.alert color="danger" title="Tickets didn't load">
                    The request timed out. Check your connection and try again.
                  </.alert>
                  <div><.button size="sm" variant="outline" phx-click="retry">Retry</.button></div>
                </.stack>
              </.card>
            </.card_grid>
          </.stack>
        </.page_shell>
      </article>
    </Shell.shell>
    """
  end
end
