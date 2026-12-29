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

  def preview(%{of: "board"} = assigns) do
    ~H"""
    <.board :let={b} id="p-board" label="Orders" on_drop="p-board" style="--lui-board-column: 7rem">
      <.board_column board={b} key="new" title="New" count={2} accepts={[]}>
        <.board_card id="p-board-1" value={1} locked>Two boxes of tape</.board_card>
        <.board_card id="p-board-2" value={2} locked>Labels, A6</.board_card>
      </.board_column>
      <.board_column board={b} key="sent" title="Sent" count={1} accepts={[]}>
        <.board_card id="p-board-3" value={3} locked>Shelf</.board_card>
      </.board_column>
    </.board>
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

  def preview(%{of: "carousel"} = assigns) do
    ~H"""
    <.carousel label="Products" min="8rem">
      <:item :for={{id, name} <- [{"mug", "Blue mug"}, {"bowl", "Soup bowl"}, {"vase", "Green vase"}]}>
        <.media_tile image_src={"/pictures/#{id}.svg"} image_alt={name} aspect_ratio="1/1">
          <:caption>{name}</:caption>
        </.media_tile>
      </:item>
    </.carousel>
    """
  end

  def preview(%{of: "gallery"} = assigns) do
    ~H"""
    <.gallery label="Screenshots" style="--lui-gallery-h: 9rem">
      <:image :for={id <- ~w(inbox phone report)} src={"/pictures/app-#{id}.svg"} alt={id} />
    </.gallery>
    """
  end

  def preview(%{of: "picture-wall"} = assigns) do
    ~H"""
    <.picture_wall
      images={for id <- ~w(inbox mug report vase invoice bowl), do: picture(id)}
      style="width: 100%; height: 11rem"
    />
    """
  end

  def preview(%{of: "cover"} = assigns) do
    ~H"""
    <.cover name="Harbor Books" />
    """
  end

  def preview(%{of: "tilt"} = assigns) do
    ~H"""
    <.tilt style="width: 12rem">
      <.media_tile image_src="/pictures/vase.svg" image_alt="Green vase" aspect_ratio="4/3">
        <:caption>Green vase</:caption>
      </.media_tile>
    </.tilt>
    """
  end

  def preview(%{of: "rise"} = assigns) do
    ~H"""
    <.rise :for={{name, n} <- Enum.with_index(["Harbor", "Tidemark"])} order={n}>
      <.card><p>{name}</p></.card>
    </.rise>
    """
  end

  def preview(%{of: "post-card"} = assigns) do
    ~H"""
    <.post_card
      title="Moving the invoices to a queue"
      href="#"
      label="Billing"
      date={~D[2026-03-04]}
      author="Ada Lovelace"
      tags={["queues"]}
    />
    """
  end

  def preview(%{of: "diagram"} = assigns) do
    ~H"""
    <.diagram
      id="p-diagram"
      label="How an order is paid"
      source={"flowchart LR\n  Cart --> Pay[Payment] --> Paid"}
    />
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
      description="Up 6% on last week"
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

  def preview(%{of: "time-strip"} = assigns) do
    ~H"""
    <.time_strip
      id="preview-time-strip"
      label="A build in time"
      axis={false}
      from={~U[2026-12-01 14:00:00Z]}
      to={~U[2026-12-01 14:10:00Z]}
      steps={[
        %{label: "Build", from: ~U[2026-12-01 14:00:00Z], to: ~U[2026-12-01 14:04:00Z], color: "success"},
        %{label: "Test", from: ~U[2026-12-01 14:04:00Z], to: ~U[2026-12-01 14:07:00Z], color: "danger"},
        %{label: "Ship", from: ~U[2026-12-01 14:07:00Z], to: ~U[2026-12-01 14:10:00Z], color: "info"}
      ]}
      bars={[
        %{from: ~U[2026-12-01 14:00:00Z], to: ~U[2026-12-01 14:03:00Z], color: "info"},
        %{from: ~U[2026-12-01 14:04:00Z], to: ~U[2026-12-01 14:07:00Z], color: "danger"},
        %{from: ~U[2026-12-01 14:07:00Z], to: ~U[2026-12-01 14:10:00Z], color: "info", variant: "striped"}
      ]}
    />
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

  def preview(%{of: "result-list"} = assigns) do
    ~H"""
    <.result_list label="What is known">
      <:result title="Checks" status="done">3 passed</:result>
      <:result title="Tests" status="failed">1 failed</:result>
      <:result title="Fast enough" status="done" claimed>Mira says</:result>
    </.result_list>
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
      <:actions><.button variant="solid" color="danger">Delete</.button></:actions>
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

  def preview(%{of: "chat-list"} = assigns) do
    ~H"""
    <nav aria-label="Chats" class="lui-chat-list" style="min-width: 14rem">
      <.chat_item label="Website" status="waiting" done={11} total={28} active />
      <.chat_item label="Billing" status="working" done={7} total={27} />
      <.chat_item label="Search" done={9} total={26} />
    </nav>
    """
  end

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
      <.accordion_item id="p-accordion-1" open>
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

  def preview(%{of: "toc"} = assigns) do
    ~H"""
    <.toc>
      <:item for="p-toc-pack">Pack the parcel</:item>
      <:item for="p-toc-label">Print the label</:item>
      <.prose size="sm">
        <h3 id="p-toc-pack">Pack the parcel</h3>
        <p>Use the box it came in.</p>
      </.prose>
    </.toc>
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
    <.tree :let={t} id="p-tree" label="Files" current_id="p-orders" open_ids={["p-lib"]}>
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
        <:actions><.button variant="solid" color="danger">Delete</.button></:actions>
      </.danger_zone_item>
    </.danger_zone>
    """
  end

  # Agent

  def preview(%{of: "chat"} = assigns) do
    ~H"""
    <.chat id="p-chat">
      <.chat_message from="user">Compare the summers</.chat_message>
      <.chat_message title="Trends" detail="Sales" time="2s">Mint is up 12%.</.chat_message>
    </.chat>
    """
  end

  def preview(%{of: "automation-sentence"} = assigns) do
    ~H"""
    <.automation_sentence id="p-automation-sentence" value="When {order}, {reply}." on_change="none">
      <:option value="order" label="an order ships" kind="trigger" />
      <:option value="reply" label="draft a reply" kind="action" />
    </.automation_sentence>
    """
  end

  def preview(%{of: "fine-tune-card"} = assigns) do
    ~H"""
    <.fine_tune_card id="p-fine-tune-card" title="Flavor card" state="edited" on_change="none">
      <:number name="width" label="Width" short="W" value={280} default={324} max={999} />
      <:number name="height" label="Height" short="H" value={96} max={999} />
      <:select name="type" label="Type" value="Classic" options={["Classic", "Limited"]} />
    </.fine_tune_card>
    """
  end

  def preview(%{of: "flowchart"} = assigns) do
    ~H"""
    <.flowchart id="p-flowchart" label="What happens to a new order">
      <:step id="order" kind="Trigger" title="New order" icon="inbox" width={180} />
      <:step id="ship" title="Pack and ship" icon="check" width={180} />
    </.flowchart>
    """
  end

  def preview(%{of: "code-block"} = assigns) do
    assigns = assign(assigns, old: "timeout: 14\nretries: 3", code: "timeout: 16\nretries: 3")

    ~H"""
    <.code_block id="p-code-block" filename="config.exs" old={@old} code={@code} />
    """
  end

  def preview(%{of: "context-cards"} = assigns) do
    ~H"""
    <.context_cards count={32}>
      <:card title="Onboarding rule" detail="290 characters" source="Onboarding.pdf" badge="PDF" color="danger">
        A new supplier needs a cold-chain certificate first.
      </:card>
    </.context_cards>
    """
  end

  def preview(%{of: "recommendation-card"} = assigns) do
    ~H"""
    <.recommendation_card id="p-recommendation-card" title="Place this order?">
      <:option value="a" title="Cone King" confidence={3}>
        Cones from <.entity_chip name="Cone King" /> in <.pill color="success">7 days</.pill>
      </:option>
      <:option value="b" title="Cedar Farms">Cones from Cedar Farms</:option>
    </.recommendation_card>
    """
  end

  def preview(%{of: "selection-actions"} = assigns) do
    ~H"""
    <.selection_actions id="p-selection-actions" on_action="edit" prompt={false}>
      Our order <.selected_text id="p-selected-text" text="has to be send" /> today.
      <:action name="improve"><.icon name="sparkles" /> Improve</:action>
    </.selection_actions>
    """
  end

  def preview(%{of: "streaming-text"} = assigns) do
    ~H"""
    <.streaming_text id="p-streaming-text" on_retry="retry">
      Pistachio grows fastest. <.citation href="https://scoops.example.com" />
      <:source title="Scoop Data" href="https://scoops.example.com" />
    </.streaming_text>
    """
  end

  def preview(%{of: "loading-state"} = assigns) do
    ~H"""
    <.loading_state id="p-loading-state" label="Reading 12 files" />
    """
  end

  def preview(%{of: "prompt-bar"} = assigns) do
    ~H"""
    <.prompt_bar id="p-prompt-bar" placeholder="Ask about your flavors" on_send="send" />
    """
  end

  def preview(%{of: "search"} = assigns) do
    ~H"""
    <.search id="p-search" placeholder="Search flavors…">
      <:result>Compare seasonal flavors</:result>
      <:result>Audit sugar costs</:result>
    </.search>
    """
  end

  def preview(%{of: "sidebar-nav"} = assigns) do
    ~H"""
    <.sidebar_nav id="p-sidebar-nav" search={false}>
      <:item label="New chat"><.icon name="pencil-square" /></:item>
      <:chat label="Supplier records" active />
      <:chat label="Flavor page ticket" />
    </.sidebar_nav>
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

  def preview(%{of: "agent-ask"} = assigns) do
    ~H"""
    <.agent_ask
      id="p-agent-ask"
      type="yes_no"
      title="Is Harbor open on Sunday?"
      on_submit={%Phoenix.LiveView.JS{}}
    />
    """
  end

  def preview(%{of: "approval-card"} = assigns) do
    ~H"""
    <.approval_card id="p-approval-card" label="Launch" style="max-width: 18rem">
      <:page id="market" title="Which market first?">
        <.choices name="p-market" options={["Food trucks", "Scoop shops"]} />
      </:page>
      <:page id="flavors" title="How many flavors?">
        <.choices name="p-flavors" options={["Three", "Five"]} />
      </:page>
    </.approval_card>
    """
  end

  def preview(%{of: "approval-expired"} = assigns) do
    ~H"""
    <.approval_expired
      id="p-approval-expired"
      state="expired"
      title="Send the restock order?"
      reason="Nobody answered in time"
      note="Asked at 2:41 PM"
      on_submit={%Phoenix.LiveView.JS{}}
    />
    """
  end

  def preview(%{of: "credential-setup"} = assigns) do
    ~H"""
    <.credential_setup id="p-credential-setup" title="Connect chat" on_submit={%Phoenix.LiveView.JS{}}>
      <:field name="p_bot_token" label="Bot token" prefix="xoxb-" />
    </.credential_setup>
    """
  end

  def preview(%{of: "tool-chips"} = assigns) do
    ~H"""
    <.tool_chips id="p-tool-chips" label="2 tool calls">
      <:tool label="Write 204 lines" icon="pencil-square" target="ChurnSchedule.tsx" />
      <:tool label="Rebuild and verify" target="npm run freeze" />
      <:file name="flavors.css" added={13} />
      <:file name="menu.ts" added={8} removed={2} />
    </.tool_chips>
    """
  end

  def preview(%{of: "task-rows"} = assigns) do
    ~H"""
    <.task_rows>
      <.task_row id="p-task-1" state="done">Verify the vendor records</.task_row>
      <.task_row id="p-task-2" state="running">
        Build the reorder list<:end>7 SKUs</:end>
      </.task_row>
    </.task_rows>
    """
  end

  def preview(%{of: "task-plan"} = assigns) do
    ~H"""
    <.task_plan id="p-task-plan" title="Restock for the weekend" on_edit="edit" on_run="run">
      <:step>Pull the sales</:step>
      <:step>Draft the order</:step>
    </.task_plan>
    """
  end

  def preview(%{of: "agent-screen"} = assigns) do
    ~H"""
    <.agent_screen id="p-agent-screen" name="Agent" cursor={{42, 53}}>
      <img src="/agent-screen.svg" alt="" />
    </.agent_screen>
    """
  end

  def preview(%{of: "agent-avatar"} = assigns) do
    ~H"""
    <div class="row">
      <.agent_avatar
        :for={name <- ["Scoop Ops", "Books", "Freezer Watch"]}
        id={"p-avatar-#{name}"}
        name={name}
        size="lg"
      />
    </div>
    """
  end

  def preview(%{of: "text"} = assigns) do
    ~H"""
    <p>Order from <.entity_chip name="Cedar Farms" color="success" /> in <.pill>7 days</.pill>.</p>
    """
  end

  def preview(%{of: "diff-table"} = assigns) do
    ~H"""
    <.diff_table
      id="p-diff-table"
      title="Proposed menu"
      rows={[
        %{id: 1, name: "Bubblegum", supplier: "kumo", change: "removed"},
        %{id: 2, name: "Pistachio", supplier: "maple", change: "added"}
      ]}
    >
      <:col :let={row} label="Flavor">{row.name}</:col>
      <:col :let={row} label="Supplier">{row.supplier}</:col>
    </.diff_table>
    """
  end

  def preview(%{of: "filter-table"} = assigns) do
    ~H"""
    <.filter_table
      id="p-filter-table"
      label="Tasks"
      on_change="filter"
      rows={[
        %{id: 1, name: "Print the menu", status: "todo"},
        %{id: 2, name: "Order cones", status: "done"}
      ]}
    >
      <:filter value="todo" color="warning">To do</:filter>
      <:filter value="done" color="success">Done</:filter>
      <:col :let={task} label="Task">{task.name}</:col>
      <:col label="Status" />
    </.filter_table>
    """
  end

  def preview(%{of: "records-table"} = assigns) do
    ~H"""
    <.records_table
      id="p-records-table"
      label="Companies"
      rows={[
        %{id: 1, name: "Aurora Scoops", tags: [{"Gelato", 4}, {"Local", 3}]},
        %{id: 2, name: "Kumo Creamery", tags: [{"Vegan", "success"}]}
      ]}
    >
      <:col :let={c} label="Company" width={200}>{c.name}</:col>
      <:col :let={c} label="Categories" icon="funnel" width={180}><.tags tags={c.tags} /></:col>
    </.records_table>
    """
  end

  def preview(%{of: "insight-cards"} = assigns) do
    ~H"""
    <.insight_cards id="p-insight-cards">
      <:card>
        <p>Rocky Road is down <.pill color="danger">-6%</.pill>.</p>
        <.insight_chart id="p-insight-chart" label="This month">
          <:series name="Rocky Road" values={[-2.9, -3.4, -3.1, -3.9, -4.4]} color="warning" />
        </.insight_chart>
      </:card>
    </.insight_cards>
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

  def preview(%{of: "inline-form"} = assigns) do
    ~H"""
    <.inline_form
      id="p-inline-form"
      title="Archive Website?"
      submit_label="Archive"
      on_submit="noop"
      on_cancel="noop"
    />
    """
  end

  def preview(%{of: "secret-dialog"} = assigns) do
    ~H"""
    <.copy_field id="p-secret" label="Your new key" value="acme_test_h7Qw2nLx" />
    """
  end

  def preview(%{of: "editable"} = assigns) do
    ~H"""
    <.editable id="p-editable" value="Autumn catalog" label="Title" on_save="rename" />
    """
  end

  def preview(%{of: "status-dot"} = assigns) do
    ~H"""
    <.stack>
      <.status_dot color="success">Running</.status_dot>
      <.status_dot color="danger">Down</.status_dot>
    </.stack>
    """
  end

  def preview(%{of: "info-tip"} = assigns) do
    ~H"""
    <span>Roles <.info_tip id="p-info-tip" label="About roles">An owner can delete the project.</.info_tip></span>
    """
  end

  def preview(%{of: "prose"} = assigns) do
    ~H"""
    <.prose size="sm">
      <h3>Returns</h3>
      <p>Send it back within <strong>30 days</strong>.</p>
    </.prose>
    """
  end

  def preview(%{of: "copy-button"} = assigns) do
    ~H"""
    <.copy_field id="p-copy" prompt="$" value="mix deps.get" />
    """
  end

  def preview(%{of: "browser-storage"} = assigns) do
    ~H"""
    <.checkbox name="p-storage" id="p-storage" label="Do not show this again" checked />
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

  def preview(%{of: "file-preview"} = assigns) do
    ~H"""
    <.file_preview name="prices.csv" text={"Item,Price\nTent,240\nStove,45\nLamp,18"} />
    """
  end

  def preview(%{of: "filter-bar"} = assigns) do
    ~H"""
    <.filter_bar id="p-filter-bar" on_change="none">
      <:filter key="status" label="Status" options={["Open", "Closed"]} value="Open" />
      <:filter key="owner" label="Owner" options={["Mira", "Jonas"]} value="Mira" />
    </.filter_bar>
    """
  end

  def preview(%{of: "activity-feed"} = assigns) do
    ~H"""
    <.activity_feed id="p-activity-feed" label="Activity">
      <.activity_item icon="document" at="2m ago">Read the order</.activity_item>
      <.activity_item icon="check" color="success" at="now">Packed box 1</.activity_item>
    </.activity_feed>
    """
  end

  def preview(%{of: "steps"} = assigns) do
    ~H"""
    <.steps label="Progress">
      <:step state="done">Paid</:step>
      <:step state="current">Packed</:step>
      <:step>Sent</:step>
    </.steps>
    """
  end

  def preview(%{of: "gantt"} = assigns) do
    assigns = assign(assigns, :now, ~U[2026-12-01 12:00:00Z])

    ~H"""
    <.gantt id="p-gantt" label="Jobs" now={@now} from={~U[2026-11-30 10:00:00Z]}>
      <.gantt_row
        :for={{title, from, hours, color} <- [{"Count", -20, 8, "success"}, {"Print", -10, 6, "accent"}]}
        from={~U[2026-11-30 10:00:00Z]}
        id={"p-gantt-#{title}"}
        title={title}
        bars={[%{from: DateTime.add(@now, from, :hour), to: DateTime.add(@now, from + hours, :hour), color: color}]}
      />
    </.gantt>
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

  def preview(%{of: "selection-bar"} = assigns) do
    ~H"""
    <.selection_bar count={3} on_clear="noop">
      <.button size="sm">Archive</.button>
    </.selection_bar>
    """
  end

  def preview(%{of: "field-rows"} = assigns) do
    ~H"""
    <.field_rows rows={["ada@example.com", "tom@example.com"]} label="Alerts go to" on_add="noop" on_remove="noop">
      <:row :let={email}><.input name="p-emails[]" value={email} aria-label="E-mail" size="sm" /></:row>
    </.field_rows>
    """
  end

  def preview(%{of: "env-input"} = assigns) do
    ~H"""
    <.env_input id="p-env" name="p-env" label="Variables" rows={3} placeholder="PORT=4000" />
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

  defp picture(id) when id in ~w(inbox report invoice), do: "/pictures/app-#{id}.svg"
  defp picture(id), do: "/pictures/#{id}.svg"
end
