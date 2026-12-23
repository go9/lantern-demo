defmodule LanternDemoWeb.Examples.Previews do
  @moduledoc """
  One small example of every component, by slug. The home page runs some of them at full size
  and the component index shows them all as pictures made of real markup.
  """
  use Phoenix.Component
  use LanternUI

  @doc "The example as markup that stays as it is: no hooks, so 63 of them load no scripts."
  def still(slug) do
    assigns = %{of: slug}

    ~H"<.preview of={@of} />"
    |> Phoenix.HTML.Safe.to_iodata()
    |> IO.iodata_to_binary()
    |> String.replace(~r/ phx-(hook|mounted)="[^"]*"/, "")
    |> Phoenix.HTML.raw()
  end

  attr :of, :string, required: true, doc: "Slug of the component."

  attr :board, :list,
    default: [{"next", "Next", ["Clean lens", "Test horn"]}, {"done", "Done", ["Refuel"]}],
    doc: "Columns of the sortable board: `{key, title, jobs}`."

  attr :moved, :string,
    default: nil,
    doc: "The job that just moved by button. It takes the focus."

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

  def preview(%{of: "dropdown"} = assigns) do
    ~H"""
    <.dropdown id="p-dropdown" label="Actions" open>
      <.dropdown_button>Rename</.dropdown_button>
      <.dropdown_button>Duplicate</.dropdown_button>
      <.dropdown_separator />
      <.dropdown_button>Archive</.dropdown_button>
    </.dropdown>
    """
  end

  def preview(%{of: "menu"} = assigns) do
    ~H"""
    <.menubar id="p-menu" label="Chart">
      <.menubar_menu id="p-menu-file" label="File">
        <.menu_item>Open</.menu_item>
      </.menubar_menu>
      <.menubar_menu id="p-menu-edit" label="Edit">
        <.menu_item>Undo</.menu_item>
      </.menubar_menu>
      <.menubar_menu id="p-menu-view" label="View">
        <.menu_item>Zoom in</.menu_item>
      </.menubar_menu>
    </.menubar>
    """
  end

  def preview(%{of: "action-bar"} = assigns) do
    ~H"""
    <.action_bar
      id="p-action-bar"
      actions={[
        %{id: "edit", label: "Edit", icon: "pencil-square"},
        %{id: "print", label: "Print", icon: "printer"}
      ]}
    />
    """
  end

  def preview(%{of: "command"} = assigns) do
    ~H"""
    <.command id="p-command" placeholder="Search…" open>
      <.command_group label="Lights">
        <.command_item value="gull-rock">Gull Rock</.command_item>
        <.command_item value="long-ledge">Long Ledge</.command_item>
        <.command_item value="tern-head">Tern Head</.command_item>
      </.command_group>
    </.command>
    """
  end

  def preview(%{of: "kbd"} = assigns) do
    ~H"""
    <div class="row">
      <.kbd keys={[:command, "K"]} /><.kbd keys={["Shift", "Enter"]} /><.kbd keys="Esc" />
    </div>
    """
  end

  # Forms

  def preview(%{of: "input"} = assigns) do
    ~H"""
    <.input id="p-input" name="p-input" label="Light name" value="Gull Rock" help_text="As printed on the chart" />
    """
  end

  def preview(%{of: "textarea"} = assigns) do
    ~H"""
    <.textarea id="p-textarea" name="p-textarea" label="Notes" rows={3} value="Lens cleaned, gasket still tight." />
    """
  end

  def preview(%{of: "select"} = assigns) do
    ~H"""
    <.select id="p-select" name="p-select" label="Rhythm" options={~w(Flashing Isophase Fixed)} value="Flashing" />
    """
  end

  def preview(%{of: "autocomplete"} = assigns) do
    ~H"""
    <.autocomplete
      id="p-autocomplete"
      name="p-autocomplete"
      label="Harbour"
      options={["Port Elia", "Saltmarsh"]}
      placeholder="Type to search"
    />
    """
  end

  def preview(%{of: "checkbox"} = assigns) do
    ~H"""
    <.stack gap="sm">
      <.checkbox id="p-checkbox-1" name="p-checkbox-1" label="Fog horn" checked />
      <.checkbox id="p-checkbox-2" name="p-checkbox-2" label="Radar beacon" />
    </.stack>
    """
  end

  def preview(%{of: "radio"} = assigns) do
    ~H"""
    <.radio id="p-radio" name="p-radio" label="Power" value="solar">
      <:radio value="solar" label="Solar" />
      <:radio value="mains" label="Mains" />
    </.radio>
    """
  end

  def preview(%{of: "switch"} = assigns) do
    ~H"""
    <.stack gap="sm">
      <.switch id="p-switch-1" name="p-switch-1" label="Lamp" checked />
      <.switch id="p-switch-2" name="p-switch-2" label="Horn" />
    </.stack>
    """
  end

  def preview(%{of: "slider"} = assigns) do
    ~H"""
    <.slider id="p-slider" name="p-slider" label="Brightness" value={65} value_text="65%" />
    """
  end

  def preview(%{of: "color-input"} = assigns) do
    ~H"""
    <.color_input id="p-color" name="p-color" label="Lens color" value="#b3126d" />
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
    <.date_picker id="p-date-picker" name="p-date-picker" label="Next visit" value={~D[2026-12-24]} />
    """
  end

  def preview(%{of: "date-range-popover"} = assigns) do
    ~H"""
    <.date_range_popover id="p-range" preset="30D" start_date="2026-11-23" end_date="2026-12-22" />
    """
  end

  def preview(%{of: "datetime-field"} = assigns) do
    ~H"""
    <.datetime_field id="p-datetime" mode={:datetime} value="2026-12-24T08:45" />
    """
  end

  # Lists and records

  def preview(%{of: "data-table"} = assigns) do
    assigns =
      assign(assigns,
        rows: [
          %{id: 1, light: "Tern Head", job: "Replace gasket"},
          %{id: 2, light: "Gull Rock", job: "Clean lens"},
          %{id: 3, light: "North Mole", job: "Test horn"}
        ],
        meta: %{
          flop: %{page_size: 10, order_by: ["light"], order_directions: ["desc"]},
          params: %{},
          current_page: 1,
          total_pages: 1,
          page_size: 10,
          total_count: 3
        }
      )

    ~H"""
    <.data_table id="p-data-table" rows={@rows} meta={@meta} path="/" pagination={false} selected_ids={[2]}>
      <:col :let={row} label="Light" field={:light} sortable>{row.light}</:col>
      <:col :let={row} label="Job" field={:job} sortable>{row.job}</:col>
    </.data_table>
    """
  end

  def preview(%{of: "table"} = assigns) do
    ~H"""
    <.table>
      <.table_head>
        <:col>Job</:col>
        <:col class="roomy">Light</:col>
        <:col class="roomy">Keeper</:col>
        <:col>Due</:col>
        <:col>Status</:col>
      </.table_head>
      <.table_body>
        <.table_row :for={
          {job, light, keeper, due, color, status} <- [
            {"Fit second battery", "Kestrel Point", "Jonas Thiel", "Today", "warning", "Under way"},
            {"Replace door gasket", "Tern Head", "Mina Oduya", "24 Dec", "neutral", "Open"},
            {"Test the fog horn", "North Mole", "Ada Kerr", "28 Dec", "neutral", "Open"},
            {"Refuel the generator", "Long Ledge", "Ada Kerr", "30 Dec", "neutral", "Open"},
            {"Clean the lens", "Gull Rock", "Mina Oduya", "19 Dec", "success", "Done"}
          ]
        }>
          <:cell>{job}</:cell>
          <:cell class="roomy">{light}</:cell>
          <:cell class="roomy">{keeper}</:cell>
          <:cell>{due}</:cell>
          <:cell><.badge color={color}>{status}</.badge></:cell>
        </.table_row>
      </.table_body>
    </.table>
    """
  end

  def preview(%{of: "list-row"} = assigns) do
    ~H"""
    <.list_row identifier="HL-41" title="Replace gasket">
      <:leading><.status_glyph status="in_progress" /></:leading>
      <:trailing>24 Dec</:trailing>
    </.list_row>
    <.list_row identifier="HL-38" title="Clean lens">
      <:leading><.status_glyph status="done" /></:leading>
      <:trailing>19 Dec</:trailing>
    </.list_row>
    """
  end

  def preview(%{of: "resource-list"} = assigns) do
    ~H"""
    <.resource_list>
      <.resource_list_item title="gull-rock" subtitle="Lit, 78% charged" />
      <.resource_list_item title="tern-head" subtitle="Lit, 88% charged" />
    </.resource_list>
    """
  end

  def preview(%{of: "description-list"} = assigns) do
    ~H"""
    <.description_list columns={1} layout="inline">
      <:item label="Built">1871</:item>
      <:item label="Height">31 m</:item>
      <:item label="Range">18 nm</:item>
    </.description_list>
    """
  end

  def preview(%{of: "inspector"} = assigns) do
    ~H"""
    <.inspector aria-label="Gull Rock">
      <.inspector_section title="Light">
        <.description_list layout="dense">
          <:item label="Status"><.badge color="success">Lit</.badge></:item>
          <:item label="Keeper">M. Oduya</:item>
        </.description_list>
      </.inspector_section>
    </.inspector>
    """
  end

  def preview(%{of: "sortable"} = assigns) do
    ~H"""
    <div class="board">
      <section :for={{key, title, jobs} <- @board} aria-label={title}>
        <h4>{title}</h4>
        <.sortable id={"board-#{key}"} key={key} group="board" event="drop" reorder>
          <ul>
            <li
              :for={job <- jobs}
              id={"job-#{key}-#{:erlang.phash2(job)}"}
              data-part="item"
              data-id={job}
              draggable="true"
              tabindex="-1"
              phx-mounted={job == @moved && Phoenix.LiveView.JS.focus()}
            >
              {job}
              <.button
                :if={key != "done"}
                size="icon-xs"
                variant="ghost"
                label={"Move #{job} on"}
                phx-click="move"
                phx-value-job={job}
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

  def preview(%{of: "price-grid"} = assigns) do
    ~H"""
    <.price_grid
      label="Spare lamps"
      columns={[
        %{key: "glass", label: "Glass"},
        %{key: "led", label: "LED"},
        %{key: "long", label: "Long life"}
      ]}
      rows={[%{key: "35", label: "35 W"}, %{key: "70", label: "70 W"}, %{key: "150", label: "150 W"}]}
      cells={
        %{
          {"35", "glass"} => %{price: "$12"},
          {"35", "led"} => %{price: "$29"},
          {"70", "glass"} => %{price: "$18"},
          {"70", "led"} => %{price: "$41"},
          {"70", "long"} => %{price: "$64"},
          {"150", "led"} => %{price: "$88"},
          {"150", "long"} => %{price: "$120"}
        }
      }
      selected={{"70", "led"}}
    />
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

  # Charts and activity

  def preview(%{of: "charts"} = assigns) do
    ~H"""
    <.bar_chart
      id="fog"
      height={220}
      aria_label="Hours of fog per month, July to December"
      series={[
        %{label: "Jul", value: 14},
        %{label: "Aug", value: 22},
        %{label: "Sep", value: 37},
        %{label: "Oct", value: 58},
        %{label: "Nov", value: 71},
        %{label: "Dec", value: 46}
      ]}
    />
    """
  end

  def preview(%{of: "stat"} = assigns) do
    ~H"""
    <.stat_card
      id="p-stat"
      label="Ships guided in"
      value="1,284"
      subtitle="Up 6% on last week"
    />
    """
  end

  def preview(%{of: "meter"} = assigns) do
    ~H"""
    <div class="caption">Fuel at Long Ledge <span>34 of 100 litres</span></div>
    <.meter label="Fuel at Long Ledge" value={34} low={40} high={70} optimum={100} value_text="34 of 100 litres" />
    """
  end

  def preview(%{of: "progress"} = assigns) do
    ~H"""
    <div class="caption">Lens survey <span>68%</span></div>
    <.progress label="Lens survey" value={68} />
    """
  end

  def preview(%{of: "timeline"} = assigns) do
    ~H"""
    <.timeline>
      <.timeline_item status={:danger} label="Failed" at="Mon 02:14" title="Lamp out at Kestrel Point" open>
        <:detail>The battery reached 0% six hours before sunrise.</:detail>
      </.timeline_item>
      <.timeline_item status={:done} label="Done" at="Mon 09:30" title="Battery swapped" />
      <.timeline_item status={:active} label="Now" at="Today" title="Watching the first night" />
      <.timeline_item status={:pending} label="Next" at="Thu 08:45" title="Supply boat with a spare" />
    </.timeline>
    """
  end

  def preview(%{of: "waterfall"} = assigns) do
    ~H"""
    <.waterfall
      label="Relight"
      ticks={for {s, pct} <- [{0, 0}, {20, 25}, {40, 50}, {60, 75}], do: %{label: "#{s} s", pct: pct}}
    >
      <.waterfall_lane label="Notice the dark" status={:done} left={0.0} width={5.0} bar_label="4 s" />
      <.waterfall_lane label="Start generator" status={:done} left={5.0} width={28.0} bar_label="22 s" />
      <.waterfall_lane label="Strike the lamp" status={:warning} left={33.0} width={39.0} bar_label="31 s" />
      <.waterfall_lane label="Turn the lens" status={:active} left={52.0} width={42.0} bar_label="34 s" />
      <.waterfall_lane label="Tell the harbour" status={:pending} queued bar_label="Waiting" />
    </.waterfall>
    """
  end

  def preview(%{of: "log-view"} = assigns) do
    ~H"""
    <.log_view label="Kestrel Point">
      <.log_line at="02:13:58" severity={:warning}>battery 1%</.log_line>
      <.log_line at="02:14:07" severity={:error}>lamp out</.log_line>
      <.log_line at="02:14:11" severity={:info}>keeper called</.log_line>
    </.log_view>
    """
  end

  # Status and feedback

  def preview(%{of: "badge"} = assigns) do
    ~H"""
    <div class="row">
      <.badge color="success">Lit</.badge>
      <.badge color="warning">Low</.badge>
      <.badge color="danger">Dark</.badge>
      <.badge>Retired</.badge>
    </div>
    """
  end

  def preview(%{of: "state-glyph"} = assigns) do
    ~H"""
    <div class="row">
      <.status_glyph :for={s <- ~w(todo in_progress done cancelled)} status={s} />
      <.priority_glyph :for={p <- ~w(low medium high)} priority={p} />
      <.run_glyph :for={r <- ~w(running passed failed)} state={r} />
    </div>
    """
  end

  def preview(%{of: "alert"} = assigns) do
    ~H"""
    <.alert id="p-alert" color="warning" title="Gale warning until 04:00" hide_close>
      Supply boats stay in harbour.
    </.alert>
    """
  end

  def preview(%{of: "toast"} = assigns) do
    ~H"""
    <.toast_group id="p-toast" flash={%{"info" => "Tern Head is back in service."}} />
    """
  end

  def preview(%{of: "empty-state"} = assigns) do
    ~H"""
    <.empty_state icon="inbox" title="No jobs today">Every light is in order.</.empty_state>
    """
  end

  def preview(%{of: "loading"} = assigns) do
    ~H"""
    <div class="row">
      <.loading :for={v <- ~w(ring dots-bounce dots-scale)} variant={v} />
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

  # Overlays

  def preview(%{of: "modal"} = assigns) do
    ~H"""
    <.modal id="p-modal" aria_label="Rename light" open>
      <.stack>
        <.input id="p-modal-name" name="p-modal-name" label="New name" value="Gull Rock" />
        <div class="row end"><.button variant="solid">Rename</.button></div>
      </.stack>
    </.modal>
    """
  end

  def preview(%{of: "alert-dialog"} = assigns) do
    ~H"""
    <.alert_dialog id="p-alert-dialog" open>
      <:title>Turn off the light?</:title>
      <:description>Ships will not see Gull Rock.</:description>
      <:cancel><.button>Keep it lit</.button></:cancel>
      <:action><.button variant="solid" color="danger">Turn off</.button></:action>
    </.alert_dialog>
    """
  end

  def preview(%{of: "sheet"} = assigns) do
    ~H"""
    <.sheet id="p-sheet" title="Filters" open>
      <.stack gap="sm">
        <.checkbox id="p-sheet-1" name="p-sheet-1" label="Lit" checked />
        <.checkbox id="p-sheet-2" name="p-sheet-2" label="Out of service" />
      </.stack>
    </.sheet>
    """
  end

  def preview(%{of: "popover"} = assigns) do
    ~H"""
    <.popover id="p-popover" open>
      <.button>Tide</.button>
      <:content><p class="pad">High water 14:20, 4.1 m</p></:content>
    </.popover>
    """
  end

  def preview(%{of: "tooltip"} = assigns) do
    ~H"""
    <.tooltip id="p-tooltip" value="Copy position" open>
      <.button>Copy</.button>
    </.tooltip>
    """
  end

  # Navigation and layout

  def preview(%{of: "app-shell"} = assigns) do
    ~H"""
    <.app_shell id="p-app-shell">
      <:brand>Harbour</:brand>
      <:sidebar>
        <.nav_group label="Watch">
          <.nav_item label="Lights" icon="map-pin" active />
          <.nav_item label="Jobs" icon="inbox" badge="4" />
          <.nav_item label="Reports" icon="chart-bar" />
        </.nav_group>
      </:sidebar>
      <h4>Lights</h4>
      <p>Six in service</p>
    </.app_shell>
    """
  end

  def preview(%{of: "breadcrumb"} = assigns) do
    ~H"""
    <.breadcrumb items={[%{label: "Lights", path: "/"}, %{label: "Gull Rock", path: nil}]} />
    """
  end

  def preview(%{of: "tabs"} = assigns) do
    ~H"""
    <.tabs_list id="p-tabs" active_tab="log" variant="underline">
      <:tab name="log">Log</:tab>
      <:tab name="jobs">Jobs</:tab>
      <:tab name="chart">Chart</:tab>
    </.tabs_list>
    """
  end

  def preview(%{of: "navlist"} = assigns) do
    ~H"""
    <.navlist aria-label="Lights" heading="Lights">
      <.navlink active>Gull Rock</.navlink>
      <.navlink>Long Ledge</.navlink>
      <.navlink>Tern Head</.navlink>
    </.navlist>
    """
  end

  def preview(%{of: "accordion"} = assigns) do
    ~H"""
    <.accordion id="p-accordion">
      <.accordion_item id="p-accordion-1" expanded>
        <:header>What does isophase mean?</:header>
        <:panel>Light and dark last equally long.</:panel>
      </.accordion_item>
      <.accordion_item id="p-accordion-2">
        <:header>Who may change a light?</:header>
        <:panel>The keeper on watch. Everyone else can read.</:panel>
      </.accordion_item>
      <.accordion_item id="p-accordion-3">
        <:header>How far does it reach?</:header>
        <:panel>Gull Rock reaches 18 nautical miles in clear air.</:panel>
      </.accordion_item>
    </.accordion>
    """
  end

  def preview(%{of: "card"} = assigns) do
    ~H"""
    <.card title="Gull Rock">
      <:actions><.badge color="success">Lit</.badge></:actions>
      Last visited on 19 December.
    </.card>
    """
  end

  def preview(%{of: "side-panel"} = assigns) do
    ~H"""
    <div class="row top">
      <.side_panel_toggle id="p-side-toggle" panel_id="p-side" panel_key="preview" open />
      <.side_panel id="p-side" open>
        <div class="pad">
          <.description_list layout="dense">
            <:item label="Keeper">M. Oduya</:item>
            <:item label="Range">18 nm</:item>
            <:item label="Built">1871</:item>
          </.description_list>
        </div>
      </.side_panel>
    </div>
    """
  end

  def preview(%{of: "scroll-area"} = assigns) do
    ~H"""
    <.scroll_area label="Lights" style="height: 96px">
      <p :for={name <- ["Gull Rock", "Kestrel Point", "Long Ledge", "North Mole", "Saltmarsh", "Tern Head"]}>
        {name}
      </p>
    </.scroll_area>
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

  # Chat and media

  def preview(%{of: "avatar"} = assigns) do
    ~H"""
    <div class="row">
      <.avatar initials="MO" size="lg" /><.avatar initials="JT" /><.avatar initials="AK" size="sm" />
    </div>
    """
  end

  def preview(%{of: "message"} = assigns) do
    ~H"""
    <.stack gap="sm">
      <.message>
        <:avatar><.avatar initials="MO" size="sm" /></:avatar>
        <:header>Mina, Tern Head</:header>
        Fog coming in from the west. Horn on?
        <:footer>17:52</:footer>
      </.message>
      <.message align="end" tone="primary">
        <:header>You</:header>
        Yes, and keep it on until six.
        <:footer>17:53</:footer>
      </.message>
    </.stack>
    """
  end

  def preview(%{of: "message-scroller"} = assigns) do
    ~H"""
    <.message_scroller id="p-scroller" label="Watch channel" style="height: 130px">
      <.message_scroller_item id="p-scroller-1"><.message>Gull Rock is lit.</.message></.message_scroller_item>
      <.message_scroller_item id="p-scroller-2"><.message>Long Ledge is lit.</.message></.message_scroller_item>
      <.message_scroller_item id="p-scroller-3">
        <.message align="end" tone="primary">Thanks, all.</.message>
      </.message_scroller_item>
    </.message_scroller>
    """
  end

  def preview(%{of: "media-tile"} = assigns) do
    ~H"""
    <.media_tile aspect_ratio="4 / 3">
      <img src="/images/light.svg" alt="A lighthouse at night" width="100%" />
      <:caption>Gull Rock</:caption>
    </.media_tile>
    """
  end

  def preview(%{of: "thumbnail"} = assigns) do
    ~H"""
    <.thumbnail id="p-thumbnail" src="/images/light.svg" alt="A lighthouse at night" />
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

  def preview(%{of: "theme"} = assigns) do
    ~H"""
    <div class="row">
      <.button
        :for={accent <- ~w(#b3126d #14587f #1a7a45)}
        variant="solid"
        style={"--lantern-primary: #{accent}; --lantern-primary-fg: #fff"}
      >
        Save
      </.button>
    </div>
    """
  end
end
