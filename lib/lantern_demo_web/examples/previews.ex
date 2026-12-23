defmodule LanternDemoWeb.Examples.Previews do
  @moduledoc """
  One small example of every component, by slug. The home page runs some of them at full size
  and the component index shows them all as pictures made of real markup.
  """
  use Phoenix.Component
  use LanternUI
  use LanternUI.Agent

  @doc "The example as markup that stays as it is: no hooks, so 50 of them load no scripts."
  def still(slug) do
    assigns = %{of: slug}

    ~H"<.preview of={@of} />"
    |> Phoenix.HTML.Safe.to_iodata()
    |> IO.iodata_to_binary()
    |> String.replace(~r/ (data-)?phx-(hook|mounted)="[^"]*"/, "")
    |> Phoenix.HTML.raw()
  end

  attr :of, :string, required: true, doc: "Slug of the component."

  attr :board, :list,
    default: [{"next", "Next", ["Export to CSV", "Rate limits"]}, {"done", "Done", ["Dark mode"]}],
    doc: "Columns of the sortable board: `{key, title, tickets}`."

  attr :moved, :string,
    default: nil,
    doc: "The ticket that just moved by button. It takes the focus."

  def preview(assigns)

  # Actions

  def preview(%{of: "button"} = assigns) do
    ~H"""
    <div class="row">
      <.button variant="solid">Save</.button>
      <.button>Cancel</.button>
      <.button variant="ghost">Skip</.button>
    </div>
    """
  end

  def preview(%{of: "menubar"} = assigns) do
    ~H"""
    <.menubar id="p-menubar" label="Document">
      <.menubar_menu :for={menu <- ~w(File Edit View)} id={"p-menubar-#{menu}"} label={menu}>
        <.menu_item>Undo</.menu_item>
      </.menubar_menu>
    </.menubar>
    """
  end

  def preview(%{of: "dropdown"} = assigns) do
    ~H"""
    <.dropdown id="p-dropdown" label="Actions">
      <.dropdown_button>Rename</.dropdown_button>
      <.dropdown_button>Duplicate</.dropdown_button>
      <.dropdown_separator />
      <.dropdown_button>Archive</.dropdown_button>
    </.dropdown>
    """
  end

  def preview(%{of: "command"} = assigns) do
    ~H"""
    <.command id="p-command" placeholder="Search…" open>
      <.command_group label="Projects">
        <.command_item value="website">Website</.command_item>
        <.command_item value="mobile">Mobile app</.command_item>
        <.command_item value="billing">Billing</.command_item>
      </.command_group>
    </.command>
    """
  end

  def preview(%{of: "kbd"} = assigns) do
    ~H"""
    <div class="row">
      <.kbd keys={[:command, "K"]} /><.kbd keys={[:shift, :enter]} /><.kbd keys="Esc" />
    </div>
    """
  end

  def preview(%{of: "action-bar"} = assigns) do
    ~H"""
    <.action_bar
      id="p-action-bar"
      actions={[%{id: "ship", label: "Ship", icon: "check"}, %{id: "print", label: "Print", icon: "printer"}]}
    />
    """
  end

  # Forms

  def preview(%{of: "input"} = assigns) do
    ~H"""
    <.input id="p-input" name="p-input" label="Project name" value="Website" help_text="Shown on every invoice" />
    """
  end

  def preview(%{of: "textarea"} = assigns) do
    ~H"""
    <.textarea id="p-textarea" name="p-textarea" label="Notes" rows={3} value="Customer asked for a call on Monday." />
    """
  end

  def preview(%{of: "select"} = assigns) do
    ~H"""
    <.select id="p-select" name="p-select" label="Role" options={~w(Admin Member Viewer)} value="Member" />
    """
  end

  def preview(%{of: "autocomplete"} = assigns) do
    ~H"""
    <.autocomplete
      id="p-autocomplete"
      name="p-autocomplete"
      label="Assignee"
      options={["Priya Shah", "Tom Becker"]}
      placeholder="Type to search"
    />
    """
  end

  def preview(%{of: "checkbox"} = assigns) do
    ~H"""
    <.stack gap="sm">
      <.checkbox id="p-checkbox-1" name="p-checkbox-1" label="Email me" checked />
      <.checkbox id="p-checkbox-2" name="p-checkbox-2" label="Send a weekly report" />
    </.stack>
    """
  end

  def preview(%{of: "radio"} = assigns) do
    ~H"""
    <.radio id="p-radio" name="p-radio" label="Billing" value="monthly">
      <:radio value="monthly" label="Monthly" />
      <:radio value="yearly" label="Yearly" />
    </.radio>
    """
  end

  def preview(%{of: "switch"} = assigns) do
    ~H"""
    <.stack gap="sm">
      <.switch id="p-switch-1" name="p-switch-1" label="Two-factor sign-in" checked />
      <.switch id="p-switch-2" name="p-switch-2" label="Public profile" />
    </.stack>
    """
  end

  def preview(%{of: "slider"} = assigns) do
    ~H"""
    <.slider id="p-slider" name="p-slider" label="Storage limit" value={65} value_text="65%" />
    """
  end

  def preview(%{of: "color-input"} = assigns) do
    ~H"""
    <.color_input id="p-color" name="p-color" label="Brand color" value="#e8590c" />
    """
  end

  def preview(%{of: "price-cell"} = assigns) do
    ~H"""
    <.price_cell_group label="Condition">
      <.price_cell label="New" price="$46" />
      <.price_cell label="Like new" price="$39" selected />
      <.price_cell label="Used" price="$28" />
    </.price_cell_group>
    """
  end

  # Dates

  def preview(%{of: "calendar"} = assigns) do
    ~H"""
    <.calendar id="p-calendar" month={~D[2026-12-01]} selected={~D[2026-12-24]} week_start={1} />
    """
  end

  def preview(%{of: "date-picker"} = assigns) do
    ~H"""
    <.date_picker id="p-date-picker" name="p-date-picker" label="Due date" value={~D[2026-12-24]} />
    """
  end

  def preview(%{of: "datetime-field"} = assigns) do
    ~H"""
    <.datetime_field id="p-datetime" mode="datetime" value="2026-12-24T08:45" />
    """
  end

  # Lists and records

  def preview(%{of: "data-table"} = assigns) do
    assigns =
      assign(assigns,
        rows: [
          %{id: 1, name: "Tom Becker", role: "Member"},
          %{id: 2, name: "Priya Shah", role: "Admin"},
          %{id: 3, name: "Lena Fischer", role: "Viewer"}
        ],
        meta: %{
          flop: %{page_size: 10, order_by: ["name"], order_directions: ["desc"]},
          params: %{},
          current_page: 1,
          total_pages: 1,
          page_size: 10,
          total_count: 3
        }
      )

    ~H"""
    <.data_table id="p-data-table" rows={@rows} meta={@meta} path="/" pagination={false} show_checkboxes selected_ids={[2]}>
      <:col :let={row} label="Name" field={:name} sortable>{row.name}</:col>
      <:col :let={row} label="Role" field={:role} sortable>{row.role}</:col>
    </.data_table>
    """
  end

  def preview(%{of: "table"} = assigns) do
    ~H"""
    <.table>
      <.table_head>
        <:col>Service</:col>
        <:col class="roomy">Change</:col>
        <:col class="roomy">By</:col>
        <:col>When</:col>
        <:col>Status</:col>
      </.table_head>
      <.table_body>
        <.table_row :for={
          {service, change, by, at, color, status} <- [
            {"web", "New checkout page", "Priya Shah", "14:20", "info", "Deploying"},
            {"api", "Retry failed refunds", "Tom Becker", "13:41", "success", "Live"},
            {"worker", "Faster CSV export", "Lena Fischer", "11:06", "success", "Live"},
            {"api", "Rate limit per token", "Tom Becker", "10:32", "danger", "Failed"},
            {"web", "Dark mode for emails", "Priya Shah", "09:15", "success", "Live"}
          ]
        }>
          <:cell>{service}</:cell>
          <:cell class="roomy">{change}</:cell>
          <:cell class="roomy">{by}</:cell>
          <:cell>{at}</:cell>
          <:cell><.badge color={color}>{status}</.badge></:cell>
        </.table_row>
      </.table_body>
    </.table>
    """
  end

  def preview(%{of: "list-row"} = assigns) do
    ~H"""
    <.list_row identifier="#241" title="Export times out">
      <:leading><.status_glyph status="in_progress" /></:leading>
      <:trailing>24 Dec</:trailing>
    </.list_row>
    <.list_row identifier="#238" title="Fix login redirect">
      <:leading><.status_glyph status="done" /></:leading>
      <:trailing>19 Dec</:trailing>
    </.list_row>
    """
  end

  def preview(%{of: "description-list"} = assigns) do
    ~H"""
    <.description_list columns={1} layout="inline">
      <:item label="Plan">Team</:item>
      <:item label="Seats">12</:item>
      <:item label="Renews">1 March</:item>
    </.description_list>
    """
  end

  def preview(%{of: "sortable"} = assigns) do
    ~H"""
    <div class="board">
      <section :for={{key, title, tickets} <- @board} aria-label={title}>
        <h4>{title}</h4>
        <.sortable id={"board-#{key}"} key={key} group="board" on_drop="drop" reorder>
          <ul>
            <li
              :for={ticket <- tickets}
              id={"ticket-#{key}-#{:erlang.phash2(ticket)}"}
              data-part="item"
              data-id={ticket}
              draggable="true"
              tabindex="-1"
              phx-mounted={ticket == @moved && Phoenix.LiveView.JS.focus()}
            >
              {ticket}
              <.button
                :if={key != "done"}
                size="icon-xs"
                variant="ghost"
                label={"Move #{ticket} on"}
                phx-click="move"
                phx-value-ticket={ticket}
              >
                <.icon name="arrow-right" />
              </.button>
            </li>
          </ul>
        </.sortable>
      </section>
    </div>
    """
  end

  def preview(%{of: "pagination"} = assigns) do
    ~H"""
    <.pagination
      id="p-pagination"
      meta={%{current_page: 2, total_pages: 5, page_size: 10, total_count: 48}}
      patch_fn={fn _ -> "/" end}
      show_page_size={false}
    />
    """
  end

  def preview(%{of: "media-tile"} = assigns) do
    ~H"""
    <.media_tile_grid columns={2}>
      <.media_tile
        :for={{id, name} <- [{"mug", "Blue mug"}, {"bowl", "Soup bowl"}]}
        image_src={"/pictures/#{id}.svg"}
        image_alt={name}
        aspect_ratio="1/1"
      >
        <:caption>{name}</:caption>
      </.media_tile>
    </.media_tile_grid>
    """
  end

  def preview(%{of: "thumbnail"} = assigns) do
    ~H"""
    <div class="row">
      <.thumbnail
        :for={id <- ~w(mug bowl vase)}
        id={"p-thumbnail-#{id}"}
        src={"/pictures/#{id}.svg"}
        alt={id}
      />
      <.thumbnail id="p-thumbnail" />
    </div>
    """
  end

  # Charts and activity

  def preview(%{of: "charts"} = assigns) do
    ~H"""
    <.time_series_chart
      id="signups"
      type="bar"
      height={220}
      aria_label="Sign-ups per day in the last week"
      series={[
        %{
          id: "signups",
          label: "Sign-ups",
          points:
            for {count, day} <- Enum.with_index([14, 22, 37, 58, 71, 46, 63]) do
              %{x: Date.add(~D[2026-12-16], day), y: count}
            end
        }
      ]}
    />
    """
  end

  def preview(%{of: "stat"} = assigns) do
    ~H"""
    <.stat_card
      id="p-stat"
      label="Active users"
      value="1,284"
      subtitle="Up 6% on last week"
    />
    """
  end

  def preview(%{of: "progress"} = assigns) do
    ~H"""
    <div class="caption">Importing contacts <span>68%</span></div>
    <.progress label="Importing contacts" value={68} />
    """
  end

  def preview(%{of: "timeline"} = assigns) do
    ~H"""
    <.timeline>
      <.timeline_item status="danger" label="Failed" at="10:32" title="Deploy of api stopped" open>
        <:detail>The health check did not answer within 30 seconds.</:detail>
      </.timeline_item>
      <.timeline_item status="done" label="Done" at="10:34" title="Rolled back to the last version" />
      <.timeline_item status="active" label="Now" at="13:41" title="Fix is live, watching errors" />
      <.timeline_item status="pending" label="Next" at="Tomorrow" title="Write down what happened" />
    </.timeline>
    """
  end

  def preview(%{of: "log-view"} = assigns) do
    ~H"""
    <.log_view label="api">
      <.log_line at="14:02:07" severity="info">GET /orders 200 in 18 ms</.log_line>
      <.log_line at="14:02:09" severity="error">POST /refunds 502 from payments</.log_line>
      <.log_line at="14:02:11" severity="warning">retrying in 2 s</.log_line>
    </.log_view>
    """
  end

  def preview(%{of: "meter"} = assigns) do
    ~H"""
    <.stack gap="sm">
      <.meter value={35} low={60} high={85} optimum={0} label="Photos" />
      <.meter value={72} low={60} high={85} optimum={0} label="Videos" />
      <.meter value={94} low={60} high={85} optimum={0} label="Backups" />
    </.stack>
    """
  end

  def preview(%{of: "waterfall"} = assigns) do
    ~H"""
    <.waterfall label="Step" ticks={[%{label: "0s", pct: 0}, %{label: "60s", pct: 100}]}>
      <.waterfall_lane label="Install" status="done" width={35} bar_label="21s" />
      <.waterfall_lane label="Compile" status="done" left={35} width={30} bar_label="18s" />
      <.waterfall_lane label="Test" status="active" left={65} width={35} bar_label="21s" />
    </.waterfall>
    """
  end

  # Status and feedback

  def preview(%{of: "badge"} = assigns) do
    ~H"""
    <div class="row">
      <.badge color="success">Active</.badge>
      <.badge color="warning">Trial</.badge>
      <.badge color="danger">Past due</.badge>
      <.badge>Archived</.badge>
    </div>
    """
  end

  def preview(%{of: "status-glyph"} = assigns) do
    ~H"""
    <div class="row">
      <.status_glyph :for={s <- ~w(todo in_progress done cancelled)} status={s} />
      <.priority_glyph :for={p <- ~w(low medium high)} priority={p} />
    </div>
    """
  end

  def preview(%{of: "alert"} = assigns) do
    ~H"""
    <.alert id="p-alert" color="warning" title="Your card expires this month">
      Add a new one to keep the Team plan.
    </.alert>
    """
  end

  def preview(%{of: "toast"} = assigns) do
    ~H"""
    <.toast_group id="p-toast" flash={%{"info" => "Changes saved."}} />
    """
  end

  def preview(%{of: "empty-state"} = assigns) do
    ~H"""
    <.empty_state icon="inbox" title="No open tickets">New ones show up here.</.empty_state>
    """
  end

  def preview(%{of: "loading"} = assigns) do
    ~H"""
    <div class="row">
      <.loading :for={v <- ~w(ring dots)} variant={v} />
    </div>
    """
  end

  def preview(%{of: "skeleton"} = assigns) do
    ~H"""
    <.stack gap="sm">
      <.skeleton variant="circle" />
      <.skeleton variant="text" />
      <.skeleton variant="text" style="width: 60%" />
    </.stack>
    """
  end

  def preview(%{of: "host-badge"} = assigns) do
    ~H"""
    <div class="row">
      <.host_badge host="Fly" />
      <.host_badge host="Neon" coming_soon />
    </div>
    """
  end

  # Overlays

  def preview(%{of: "modal"} = assigns) do
    ~H"""
    <.modal id="p-modal" title="Rename the project" open>
      <.stack>
        <.input id="p-modal-name" name="p-modal-name" label="New name" value="Website" />
        <div class="row end"><.button variant="solid">Rename</.button></div>
      </.stack>
    </.modal>
    """
  end

  def preview(%{of: "alert-dialog"} = assigns) do
    ~H"""
    <.alert_dialog id="p-alert-dialog" open>
      <:title>Delete this project?</:title>
      <:description>Its tickets are deleted too.</:description>
      <:cancel><.button>Keep it</.button></:cancel>
      <:action><.button variant="solid" color="danger">Delete</.button></:action>
    </.alert_dialog>
    """
  end

  def preview(%{of: "sheet"} = assigns) do
    ~H"""
    <.sheet id="p-sheet" title="Filters" open>
      <.stack gap="sm">
        <.checkbox id="p-sheet-1" name="p-sheet-1" label="Open" checked />
        <.checkbox id="p-sheet-2" name="p-sheet-2" label="Closed" />
      </.stack>
    </.sheet>
    """
  end

  def preview(%{of: "popover"} = assigns) do
    ~H"""
    <.popover id="p-popover" open>
      <.button>Usage</.button>
      <:content><p class="pad">8,200 of 10,000 requests</p></:content>
    </.popover>
    """
  end

  def preview(%{of: "tooltip"} = assigns) do
    ~H"""
    <.tooltip id="p-tooltip" value="Copy the invite link">
      <.button>Copy</.button>
    </.tooltip>
    """
  end

  # Navigation and layout

  def preview(%{of: "app-shell"} = assigns) do
    ~H"""
    <.app_shell id="p-app-shell">
      <:brand>Acme</:brand>
      <:sidebar>
        <.nav_group label="Workspace">
          <.nav_item label="Projects" icon="folder" active />
          <.nav_item label="Inbox" icon="inbox" badge="4" />
          <.nav_item label="Reports" icon="chart-bar" />
        </.nav_group>
      </:sidebar>
      <h4>Projects</h4>
      <p>Six active</p>
    </.app_shell>
    """
  end

  def preview(%{of: "breadcrumb"} = assigns) do
    ~H"""
    <.breadcrumb items={[%{label: "Projects", path: "/"}, %{label: "Website", path: nil}]} />
    """
  end

  def preview(%{of: "tabs"} = assigns) do
    ~H"""
    <.tabs_list id="p-tabs" active_tab="log" variant="underline">
      <:tab name="log">Activity</:tab>
      <:tab name="jobs">Tickets</:tab>
      <:tab name="chart">Usage</:tab>
    </.tabs_list>
    """
  end

  def preview(%{of: "accordion"} = assigns) do
    ~H"""
    <.accordion id="p-accordion">
      <.accordion_item id="p-accordion-1" expanded>
        <:header>Can I change plans later?</:header>
        <:panel>Yes. The price changes from the next invoice.</:panel>
      </.accordion_item>
      <.accordion_item id="p-accordion-2">
        <:header>Who can invite people?</:header>
        <:panel>Admins. Members can ask an admin.</:panel>
      </.accordion_item>
      <.accordion_item id="p-accordion-3">
        <:header>What happens when I cancel?</:header>
        <:panel>You keep access until the period you paid for ends.</:panel>
      </.accordion_item>
    </.accordion>
    """
  end

  def preview(%{of: "card"} = assigns) do
    ~H"""
    <.card title="Website">
      <:actions><.badge color="success">Active</.badge></:actions>
      Deployed 2 hours ago.
    </.card>
    """
  end

  def preview(%{of: "separator"} = assigns) do
    ~H"""
    <.stack>
      <span>Sign in with a passkey</span>
      <.separator text="or" />
      <span>Use your email address</span>
    </.stack>
    """
  end

  def preview(%{of: "top-shell"} = assigns) do
    ~H"""
    <.top_shell id="p-top-shell">
      <:brand><strong>Acme</strong></:brand>
      <:nav>
        <.top_nav_item label="Recipes" active />
        <.top_nav_item label="Menus" />
      </:nav>
      Twelve recipes
    </.top_shell>
    """
  end

  def preview(%{of: "navlist"} = assigns) do
    ~H"""
    <.navlist heading="Account">
      <.navlink icon="pencil-square" active>Profile</.navlink>
      <.navlink icon="document">Billing</.navlink>
      <.navlink icon="clock">Sign-ins</.navlink>
    </.navlist>
    """
  end

  def preview(%{of: "page-layout"} = assigns) do
    ~H"""
    <.page_section title="People" description="Who can see this order.">
      <:actions><.button size="sm">Invite</.button></:actions>
      <.list_row title="Priya Shah" />
      <.list_row title="Tom Becker" />
    </.page_section>
    """
  end

  def preview(%{of: "side-panel"} = assigns) do
    ~H"""
    <.side_panel id="p-side-panel" aria-label="Properties">
      <.side_panel_section title="Properties">
        <.description_list layout="dense">
          <:item label="Status">In progress</:item>
          <:item label="Owner">Priya Shah</:item>
        </.description_list>
      </.side_panel_section>
    </.side_panel>
    """
  end

  # Chat and media

  def preview(%{of: "avatar"} = assigns) do
    ~H"""
    <div class="row">
      <.avatar initials="PS" size="lg" /><.avatar initials="TB" /><.avatar initials="LF" size="sm" />
    </div>
    """
  end

  def preview(%{of: "message"} = assigns) do
    ~H"""
    <.stack gap="sm">
      <.message>
        <:avatar><.avatar initials="PS" size="sm" /></:avatar>
        <:header>Priya, Support</:header>
        The export works again. Can you check?
        <:footer>17:52</:footer>
      </.message>
      <.message align="end" color="primary">
        <:header>You</:header>
        Just tried it, all good. Thanks!
        <:footer>17:53</:footer>
      </.message>
    </.stack>
    """
  end

  def preview(%{of: "message-scroller"} = assigns) do
    ~H"""
    <.message_scroller id="p-scroller" label="Support" style="height: 130px">
      <.message_scroller_item id="p-scroller-1"><.message>Is the export fixed?</.message></.message_scroller_item>
      <.message_scroller_item id="p-scroller-2"><.message>Yes, since this morning.</.message></.message_scroller_item>
      <.message_scroller_item id="p-scroller-3">
        <.message align="end" color="primary">Great, thanks.</.message>
      </.message_scroller_item>
    </.message_scroller>
    """
  end

  def preview(%{of: "tree"} = assigns) do
    ~H"""
    <.tree :let={t} id="p-tree" label="Files" current_id="p-orders" expanded_ids={["p-lib"]}>
      <.tree_item tree={t} id="p-lib" label="lib">
        <.tree_item tree={t} id="p-orders" label="orders.ex" />
        <.tree_item tree={t} id="p-refunds" label="refunds.ex" />
      </.tree_item>
      <.tree_item tree={t} id="p-mix" label="mix.exs" />
    </.tree>
    """
  end

  def preview(%{of: "split-pane"} = assigns) do
    ~H"""
    <.split_pane id="p-split" label="Width of the list">
      <:primary><div class="pad">Tickets</div></:primary>
      <:secondary><div class="pad">Export times out</div></:secondary>
    </.split_pane>
    """
  end

  def preview(%{of: "flow-canvas"} = assigns) do
    ~H"""
    <.flow_canvas
      id="p-flow"
      label="A service and its database"
      nodes={[%{id: "p-web", label: "web", width: 110}, %{id: "p-main", label: "orders", width: 110}]}
      edges={[%{source: "p-web", target: "p-main"}]}
    />
    """
  end

  def preview(%{of: "diff-viewer"} = assigns) do
    ~H"""
    <.diff_viewer
      id="p-diff"
      old={"region: frankfurt\nmachines: 2\nport: 4000"}
      new={"region: frankfurt\nmachines: 3\nport: 4000"}
    />
    """
  end

  def preview(%{of: "settings"} = assigns) do
    ~H"""
    <.danger_zone>
      <.danger_zone_item title="Delete the project" description="Its tickets are gone for good.">
        <:action><.button variant="solid" color="danger">Delete</.button></:action>
      </.danger_zone_item>
    </.danger_zone>
    """
  end

  # Agent

  def preview(%{of: "loading-state"} = assigns) do
    ~H"""
    <.loading_state id="p-loading-state" label="Reading 12 files" />
    """
  end

  def preview(%{of: "thinking"} = assigns) do
    ~H"""
    <.thinking id="p-thinking">
      <:step>Reading the briefs</:step>
      <:step detail="6 flavors">Comparing notes</:step>
    </.thinking>
    """
  end

  def preview(%{of: "text"} = assigns) do
    ~H"""
    <p>Order from <.entity_chip name="Cedar Farms" color="success" /> in <.pill>7 days</.pill>.</p>
    """
  end

  # Theme and icons

  def preview(%{of: "icon"} = assigns) do
    ~H"""
    <div class="row icons">
      <.icon :for={name <- ~w(map-pin calendar cloud clock inbox photo printer trash)} name={name} />
    </div>
    """
  end

  def preview(%{of: "relative-time"} = assigns) do
    ~H"""
    <p>Paid <.relative_time datetime={DateTime.add(DateTime.utc_now(), -200)} /></p>
    """
  end

  def preview(%{of: "collapsible"} = assigns) do
    ~H"""
    <.collapsible open>
      <:header>Advanced</:header>
      Timeout: 30 seconds
    </.collapsible>
    """
  end

  def preview(%{of: "copy-button"} = assigns) do
    ~H"""
    <.copy_field id="p-copy" prompt="$" value="mix deps.get" />
    """
  end

  def preview(%{of: "shortcut"} = assigns) do
    ~H"""
    <.kbd keys="C" /> New task
    """
  end

  def preview(%{of: "tags-input"} = assigns) do
    ~H"""
    <.tags_input id="p-tags" name="p" label="Labels" value={["printer", "urgent"]} />
    """
  end

  def preview(%{of: "file-upload"} = assigns) do
    ~H"""
    <.file_upload
      id="p-upload"
      label="Photos"
      on_cancel="none"
      upload={%Phoenix.LiveView.UploadConfig{name: :p, ref: "p-upload-input", accept: ".jpg,.png"}}
    />
    """
  end

  def preview(%{of: "toggle-group"} = assigns) do
    ~H"""
    <.toggle_group name="p-days" label="Open on" value={["mon"]}>
      <:toggle value="mon">Mon</:toggle>
      <:toggle value="tue">Tue</:toggle>
      <:toggle value="wed">Wed</:toggle>
    </.toggle_group>
    """
  end

  def preview(%{of: "theme"} = assigns) do
    ~H"""
    <div class="row">
      <.button
        :for={accent <- ~w(#e8590c #1d4ed8 #15803d)}
        variant="solid"
        style={"--lantern-primary: #{accent}; --lantern-primary-fg: #fff"}
      >
        Save
      </.button>
    </div>
    """
  end
end
