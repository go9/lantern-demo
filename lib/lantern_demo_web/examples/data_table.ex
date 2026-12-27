defmodule LanternDemoWeb.Examples.DataTable do
  @moduledoc false
  use LanternDemoWeb.Site.Example

  import Phoenix.LiveView, only: [stream: 3, stream_insert: 4]

  @people ~w(Priya Tom Lena Marcus Sofia Dan Aiko Elif)
  @orders (for i <- 1..57 do
             %{
               id: 1048 - i,
               customer: Enum.at(@people, rem(i * 5, 8)),
               status: Enum.at(~w(paid shipped refunded), rem(i * 7, 3)),
               placed: Date.add(~D[2026-12-01], -i),
               total: rem(i * 137, 400) + 12
             }
           end)

  @tasks [
    {1, 0, "Autumn catalog", "doing", "Priya", "Photos are done, prices are next"},
    {2, 1, "Take the photos", "done", "Tom", "34 of 34 products"},
    {3, 1, "Check the prices with the shop in Turin and with the one in Lyon", "doing", "Lena",
     "Waits for the new price list, which comes on Monday"},
    {4, 1, "Print a proof", "todo", "Tom", "Two copies on the thick paper"},
    {5, 0, "Labels in three languages", "todo", "Lena", "German is written, Italian is not"},
    {6, 0, "Move the returns desk", "done", "Priya", "It is next to the door now"},
    {7, 0, "Count the shelves", "todo", "Tom", "Row A to F, before the winter stock comes"}
  ]
  @tasks (for {id, depth, title, state, owner, note} <- @tasks do
            %{id: id, depth: depth, title: title, state: state, owner: owner, note: note}
          end)

  example :table,
          "Sort, search, filter and page",
          "The table keeps its state in the address, so people can share a view. Here the rows come from memory. In an app they come from Flop.",
          ~S"""
          <.data_table
            id="orders"
            rows={@rows}
            meta={@meta}
            path="/components/data-table"
            search_field={:customer}
            search_placeholder="Search customers…"
          >
            <:filter field={:status} label="Status" options={~w(paid shipped refunded)} />
            <:filter field={:placed} label="Placed" type={:date_range} />
            <:col :let={order} label="Order" field={:id} sortable>#{order.id}</:col>
            <:col :let={order} label="Customer" field={:customer} sortable>{order.customer}</:col>
            <:col :let={order} label="Status" field={:status}>
              <.badge>{order.status}</.badge>
            </:col>
            <:col :let={order} label="Placed"><time>{order.placed}</time></:col>
            <:col :let={order} label="Total" field={:total} sortable numeric>${order.total}</:col>
            <:empty>No order matches.</:empty>
          </.data_table>
          """

  example :page,
          "The whole page",
          "One press in Filter applies it, and what is on has its own line. The switch at the foot of Filter turns the second line off. The board is another view of the same tasks. A task with others below it has no checkbox.",
          ~S"""
          <.data_table
            id="work"
            rows={@tasks}
            meta={@work_meta}
            path="/components/data-table"
            active_view={@view}
            search_field={:title}
            filter_picker
            column_settings
            row_depth={& &1.depth}
            row_open={fn _task -> true end}
            row_selectable={&(&1.id != 1)}
            selectable_count={Enum.count(@tasks, &(&1.id != 1))}
            selected_ids={@picked}
            count_label={{"1 task", "%{count} tasks"}}
            simple_phone
            flush
          >
            <:filter
              field={:state}
              label="Status"
              options={[{"To do", "todo"}, {"Doing", "doing"}, {"Done", "done"}]}
              multiple
            />
            <:filter
              field={:owner}
              label="Owner"
              options={~w(Priya Tom Lena)}
            />
            <:filter_footer>
              <.switch
                id="two-lines"
                name="two"
                label="Two lines in each row"
                size="sm"
                checked={@two?}
                phx-click="two-lines"
              />
            </:filter_footer>
            <:col :let={task} label="Task" field={:title} sortable truncate>{task.title}</:col>
            <:second_line :let={task} :if={@two?}>{task.note}</:second_line>
            <:col :let={task} :if={!@two?} label="Note" truncate hide_below="sm">{task.note}</:col>
            <:col :let={task} label="Status" hide_below="sm">
              <span style="display: flex; align-items: center; gap: 0.375rem">
                <.status_glyph status={@glyphs[task.state]} muted /> {@states[task.state]}
              </span>
            </:col>
            <:col :let={task} label="Owner" hide_below="sm">{task.owner}</:col>
            <:stacked :let={task}>{@states[task.state]}, {task.owner}</:stacked>
            <:row_action :let={task}>
              <.row_menu id={"task-#{task.id}"} label={"Actions for #{task.title}"}>
                <.dropdown_button phx-click="copy-task">Copy the link</.dropdown_button>
              </.row_menu>
            </:row_action>
            <:bulk_action label="Set to done" event="finish" />
            <:board>
              <.board :let={b} id="work-board" label="Tasks" on_drop="move-task" flush>
                <.board_column
                  :for={{key, title} <- [{"todo", "To do"}, {"doing", "Doing"}, {"done", "Done"}]}
                  board={b}
                  key={key}
                  title={title}
                  count={Enum.count(@tasks, &(&1.state == key))}
                  empty="Nothing here"
                >
                  <.board_card
                    :for={task <- Enum.filter(@tasks, &(&1.state == key))}
                    id={"task-card-#{task.id}"}
                    value={task.id}
                  >
                    {task.title}
                    <:footer>{task.owner}</:footer>
                  </.board_card>
                </.board_column>
              </.board>
            </:board>
            <:empty>No task matches.</:empty>
          </.data_table>
          """

  example :toolbar,
          "Quick filters and named groups",
          "Beside many quick filters the tools stay together. Filter can have a line around it, and each choice its own mark. A group that is alone on the page keeps its name: press Done.",
          ~S"""
          <.data_table
            id="queue"
            group={
              for {state, name} <- [{"todo", "To do"}, {"doing", "Doing"}, {"done", "Done"}],
                  do: {name, Enum.filter(@tasks, &(&1.state == state))}
            }
            label_lone_group
            meta={@work_meta}
            path="/components/data-table"
            search_field={:title}
            filter_picker
            filters_variant="outline"
            column_settings
            pagination={false}
          >
            <:tab label="All" count={length(@all_tasks)} />
            <:tab
              :for={{state, name} <- [{"todo", "To do"}, {"doing", "Doing"}, {"done", "Done"}]}
              label={name}
              count={Enum.count(@all_tasks, &(&1.state == state))}
              filters={[%{field: "state", value: state}]}
            />
            <:filter
              field={:state}
              label="Status"
              options={[{"To do", "todo"}, {"Doing", "doing"}, {"Done", "done"}]}
            />
            <:filter field={:owner} label="Owner" options={~w(Priya Tom Lena)} />
            <:filter_icon :let={state} field={:state}>
              <.status_glyph status={@glyphs[state.value]} muted />
            </:filter_icon>
            <:filter_icon :let={owner} field={:owner}>
              <.avatar initials={String.first(owner.value)} size="xs" />
            </:filter_icon>
            <:col :let={task} label="Task" field={:title} sortable truncate>{task.title}</:col>
            <:col :let={task} label="Owner">{task.owner}</:col>
            <:empty>No task matches.</:empty>
          </.data_table>
          """

  example :waiting,
          "Before there are rows",
          "While the rows load, the titles stay and bars hold their place. Before the first row, faded ones show what will come.",
          ~S"""
          <.data_table
            id="guests"
            rows={@guests}
            meta={%{@one_page | total_count: length(@guests)}}
            path="/components/data-table"
            loading={@loading? && 3}
            empty_rows
            count_label={{"1 guest", "%{count} guests"}}
          >
            <:toolbar>
              <.button size="sm" phx-click="load-guests">Load again</.button>
              <.button :if={@guests != []} size="sm" phx-click="no-guests">Remove all</.button>
            </:toolbar>
            <:col :let={guest} label="Guest">{guest.email}</:col>
            <:col :let={guest} label="Role">{guest.role}</:col>
            <:empty>
              <.empty_state title="Invite your first guest">
                Guests see one project and nothing else.
                <:actions><.button variant="solid" phx-click="load-guests">Invite three</.button></:actions>
              </.empty_state>
            </:empty>
          </.data_table>
          """

  example :select,
          "Select and act",
          "A bulk action adds the checkboxes, and shows up when something is selected. Shift-click selects every row in between. The server keeps the selection. With fill the table is as high as what is around it, and only the rows scroll.",
          ~S"""
          <div style="display: flex; flex-direction: column; height: 24rem">
            <.data_table
              id="invites"
              rows={@invites}
              meta={%{@one_page | total_count: length(@invites)}}
              path="/components/data-table"
              pagination={false}
              selected_ids={@selected}
              fill
              flush
            >
              <:col :let={invite} label="Invite">{invite.email}</:col>
              <:col :let={invite} label="Role">{invite.role}</:col>
              <:bulk_action label="Withdraw" icon="trash" event="withdraw" />
              <:empty>
                No open invites. <.button size="sm" phx-click="restore">Bring them back</.button>
              </:empty>
            </.data_table>
          </div>
          """

  example :row_menu,
          "Actions for one row",
          "Put them behind one button at the end of the row.",
          ~S"""
          <.data_table
            id="keys"
            rows={[
              %{id: 1, name: "Website", used: "2 minutes ago"},
              %{id: 2, name: "Data import", used: "3 days ago"}
            ]}
            meta={@one_page}
            path="/components/data-table"
            pagination={false}
          >
            <:col :let={key} label="API key">{key.name}</:col>
            <:col :let={key} label="Last used">{key.used}</:col>
            <:row_action :let={key}>
              <.row_menu id={"key-#{key.id}"} label={"Actions for #{key.name}"}>
                <.dropdown_button phx-click="rename-key">Rename</.dropdown_button>
                <.dropdown_button phx-click="revoke-key" color="danger">Revoke</.dropdown_button>
              </.row_menu>
            </:row_action>
          </.data_table>
          """

  example :layouts,
          "Columns and cards",
          "People choose what they see. The layout is in the address, and the browser remembers the columns. Type starts hidden.",
          ~S"""
          <.data_table
            id="files"
            rows={[
              %{id: 1, name: "Annual report.pdf", owner: "Priya Shah", size: "2.4 MB", type: "PDF"},
              %{id: 2, name: "Logo.svg", owner: "Tom Becker", size: "12 KB", type: "Image"},
              %{id: 3, name: "Interview.mp3", owner: "Lena Fischer", size: "48 MB", type: "Sound"}
            ]}
            meta={@one_page}
            path="/components/data-table"
            active_view={@view}
            pagination={false}
            column_settings
          >
            <:col :let={file} label="Name">{file.name}</:col>
            <:col :let={file} label="Owner">{file.owner}</:col>
            <:col :let={file} label="Type" hidden>{file.type}</:col>
            <:col :let={file} label="Size" numeric>{file.size}</:col>
            <:card :let={file}>
              <strong>{file.name}</strong>
              <div>{file.owner}, {file.size}</div>
            </:card>
          </.data_table>
          """

  example :stream,
          "Rows from a stream",
          "The server keeps no copy of the rows and sends only the new one.",
          ~S"""
          <.data_table
            id="visits"
            title="Visits"
            rows={@streams.visits}
            meta={%{@one_page | total_count: @visits}}
            path="/components/data-table"
            pagination={false}
          >
            <:header_action><.button size="sm" phx-click="visit">Visit</.button></:header_action>
            <:col :let={visit} label="Page">{visit.page}</:col>
            <:col :let={visit} label="From">{visit.from}</:col>
            <:empty>No visits yet.</:empty>
          </.data_table>
          """

  example :tree,
          "Rows below rows",
          "Rows open in the browser, which remembers it. The arrow is in the main column. When the table is narrow, the other columns become a second line. With the keyboard: J, K, Enter and the arrows.",
          ~S"""
          <.data_table
            id="tasks"
            rows={[
              %{id: 1, depth: 0, title: "Autumn catalog", state: "Doing"},
              %{id: 2, depth: 1, title: "Photos", state: "Done"},
              %{id: 3, depth: 1, title: "Prices", state: "To do"},
              %{id: 4, depth: 2, title: "Ask the supplier in Turin about the new boxes", state: "To do"},
              %{id: 5, depth: 0, title: "Winter window", state: "To do"}
            ]}
            meta={@one_page}
            path="/components/data-table"
            pagination={false}
            row_depth={& &1.depth}
            row_open={&(&1.id == 1)}
            row_navigate={&"/components/tree?task=#{&1.id}"}
            data-lantern-list-nav="page"
          >
            <:col :let={task} label="No.">{task.id}</:col>
            <:col :let={task} label="Task" main truncate>{task.title}</:col>
            <:col :let={task} label="State" hide_below="sm">{task.state}</:col>
            <:stacked :let={task}>{task.state}</:stacked>
          </.data_table>
          """

  example :indent,
          "Rows that belong to one",
          "Set in below the row they come from, with nothing to fold.",
          ~S"""
          <.data_table
            id="copies"
            rows={[
              %{id: 1, name: "orders", from: nil, size: "12 GB"},
              %{id: 2, name: "orders-test", from: 1, size: "0.2 GB"},
              %{id: 3, name: "orders-review", from: 1, size: "0.1 GB"},
              %{id: 4, name: "customers", from: nil, size: "3 GB"}
            ]}
            meta={@one_page}
            path="/components/data-table"
            pagination={false}
            row_indent={&if(&1.from, do: 1, else: 0)}
          >
            <:col :let={base} label="Database" main>{base.name}</:col>
            <:col :let={base} label="Size">{base.size}</:col>
          </.data_table>
          """

  example :details,
          "Rows that open",
          "One press shows more below the row. A row with nothing more to say has no arrow, and the cells stay on its first line.",
          ~S"""
          <.data_table
            id="deploys"
            rows={[
              %{id: 1, name: "web", change: "Faster search", result: "Failed", log: "2 of 214 tests failed."},
              %{id: 2, name: "worker", change: "Retry a payment once", result: "Live", log: nil},
              %{id: 3, name: "web", change: "New price page", result: "Failed", log: "The build ran out of memory."}
            ]}
            meta={@one_page}
            path="/components/data-table"
            pagination={false}
            align="top"
            row_toggle={&if(&1.log, do: JS.push("open-deploy", value: %{id: &1.id}))}
            row_expanded={&(&1.id == @open_deploy)}
          >
            <:col :let={deploy} label="Deploy" main>{deploy.name}</:col>
            <:col :let={deploy} label="Result">
              <.badge color={if deploy.log, do: "danger", else: "success"}>{deploy.result}</.badge>
            </:col>
            <:second_line :let={deploy}>{deploy.change}</:second_line>
            <:row_detail :let={deploy}>{deploy.log}</:row_detail>
          </.data_table>
          """

  @keyboard [
    {["Tab"], "Move to the next control: header, checkbox, row menu, page."},
    {["Enter"], "Sort by the column, open the menu or go to the page."},
    {["Space"], "Select the row."},
    {["Shift", "E"], "With expandable: give the table the whole window. Esc goes back."}
  ]

  @accessibility [
    "It is a real table. A sorted header says so, and hidden text names the column of row actions.",
    "The main cell names the checkbox of its row.",
    "Give every row_menu a label that says which row it is.",
    "A row with row_navigate is one real link, named by its main cell."
  ]

  @pages [{"/pricing", "Search"}, {"/docs", "Newsletter"}, {"/", "Direct"}]

  @invites (for {name, id} <-
                  Enum.with_index(
                    ~w(nina ben carla omar julia peter yuki sam ines david mia paul),
                    1
                  ) do
              %{
                id: id,
                email: "#{name}@example.com",
                role: Enum.at(~w(Admin Member Viewer), rem(id, 3))
              }
            end)

  @states %{"todo" => "To do", "doing" => "Doing", "done" => "Done"}
  @glyphs %{"todo" => "todo", "doing" => "in_progress", "done" => "done"}

  def init(socket) do
    socket
    |> stream(:visits, [visit(1), visit(2)])
    |> assign(
      all_tasks: @tasks,
      states: @states,
      glyphs: @glyphs,
      picked: MapSet.new(),
      open_deploy: 1,
      two?: true,
      guests: [],
      loading?: false,
      visits: 2,
      invites: @invites,
      selected: MapSet.new([1, 2]),
      one_page: %{
        flop: %{page_size: 10, order_by: [], order_directions: []},
        params: %{},
        current_page: 1,
        total_pages: 1,
        page_size: 10,
        total_count: 3
      }
    )
  end

  # Two tables of this page keep their filters in the address, each its own fields.
  def params(params, socket) do
    work = filters_on(params, ~w(title state owner))
    orders = filters_on(params, ~w(customer status placed))
    filters = for filter <- orders, do: {filter["field"], filter["op"], filter["value"]}

    order_by = Enum.find(~w(id customer total), "id", &(&1 in List.wrap(params["order_by"])))
    direction = if params["order_directions"] == ["asc"], do: "asc", else: "desc"
    size = number(params["page_size"], 10)

    found =
      @orders
      |> Enum.filter(fn order -> Enum.all?(filters, &match(order, &1)) end)
      |> Enum.sort_by(
        &Map.fetch!(&1, String.to_existing_atom(order_by)),
        String.to_existing_atom(direction)
      )

    pages = max(ceil(length(found) / size), 1)
    page = min(number(params["page"], 1), pages)

    assign(socket,
      view: params["view"],
      rows: Enum.slice(found, (page - 1) * size, size),
      meta: %{
        flop: %{page_size: size, order_by: [order_by], order_directions: [direction]},
        params:
          Map.put(Map.take(params, ~w(order_by order_directions page_size)), "filters", orders),
        current_page: page,
        total_pages: pages,
        page_size: size,
        total_count: length(found)
      },
      work_filters: work,
      work_order: {params["order_by"], params["order_directions"]}
    )
    |> tasks()
  end

  defp filters_on(params, fields) do
    for {_, %{"field" => field, "value" => _} = filter} <- params["filters"] || %{},
        field in fields,
        do: filter
  end

  defp tasks(socket) do
    filters = socket.assigns.work_filters
    {by, directions} = socket.assigns.work_order

    found =
      Enum.filter(socket.assigns.all_tasks, fn task -> Enum.all?(filters, &task?(task, &1)) end)

    by_title? = by == ["title"]
    sorted = if by_title?, do: Enum.sort_by(found, & &1.title), else: found
    sorted = if by_title? and directions == ["desc"], do: Enum.reverse(sorted), else: sorted
    # Part of the tasks, or in another order, is a flat list.
    whole? = filters == [] and not by_title?
    params = %{"filters" => filters}

    params =
      if by_title?,
        do: Map.merge(params, %{"order_by" => by, "order_directions" => directions}),
        else: params

    assign(socket,
      tasks: if(whole?, do: sorted, else: Enum.map(sorted, &%{&1 | depth: 0})),
      work_meta: %{socket.assigns.one_page | params: params, total_count: length(found)}
    )
  end

  defp task?(task, %{"field" => "title", "value" => text}),
    do: String.contains?(String.downcase(task.title), String.downcase("#{text}"))

  defp task?(task, %{"field" => "state", "value" => states}), do: task.state in List.wrap(states)
  defp task?(task, %{"field" => "owner", "value" => owner}), do: task.owner == owner

  defp set_state(socket, ids, state) do
    socket
    |> update(:all_tasks, fn tasks ->
      Enum.map(tasks, &if(to_string(&1.id) in ids, do: %{&1 | state: state}, else: &1))
    end)
    |> tasks()
  end

  defp visit(id) do
    {page, from} = Enum.at(@pages, rem(id, 3))
    %{id: id, page: page, from: from}
  end

  defp match(order, {"customer", _, name}),
    do: String.contains?(String.downcase(order.customer), String.downcase(name))

  defp match(order, {"status", _, status}), do: status in ["", order.status]

  defp match(order, {"placed", op, text}) do
    case {op, Date.from_iso8601(text)} do
      {">=", {:ok, date}} -> not Date.before?(order.placed, date)
      {"<=", {:ok, date}} -> not Date.after?(order.placed, date)
      _ -> true
    end
  end

  defp match(_order, _filter), do: true

  defp number(text, default) do
    case Integer.parse(text || "") do
      {n, ""} when n in 1..100 -> n
      _ -> default
    end
  end

  def handle_event("toggle_select", %{"table" => "work", "id" => id}, socket) do
    id = MapSet.new([String.to_integer(id)])
    {:noreply, update(socket, :picked, &MapSet.symmetric_difference(&1, id))}
  end

  def handle_event("select_all_page", %{"table" => "work"}, socket) do
    all = MapSet.new(for %{id: id} when id != 1 <- socket.assigns.tasks, do: id)
    all = if socket.assigns.picked == all, do: MapSet.new(), else: all
    {:noreply, assign(socket, picked: all)}
  end

  def handle_event("select_all_matching", %{"table" => "work"}, socket),
    do:
      {:noreply,
       assign(socket, picked: MapSet.new(for t <- socket.assigns.tasks, t.id != 1, do: t.id))}

  def handle_event("clear_selection", %{"table" => "work"}, socket),
    do: {:noreply, assign(socket, picked: MapSet.new())}

  def handle_event("finish", _params, socket) do
    ids = Enum.map(socket.assigns.picked, &to_string/1)
    {:noreply, socket |> set_state(ids, "done") |> assign(picked: MapSet.new())}
  end

  def handle_event("move-task", %{"ids" => ids, "to" => to}, socket) when is_map_key(@states, to),
    do: {:noreply, set_state(socket, ids, to)}

  def handle_event("open-deploy", %{"id" => id}, socket),
    do: {:noreply, update(socket, :open_deploy, &if(&1 != id, do: id))}

  def handle_event("two-lines", _params, socket), do: {:noreply, update(socket, :two?, &(!&1))}

  def handle_event("load-guests", _params, socket) do
    Process.send_after(self(), "guests", 1500)
    {:noreply, assign(socket, loading?: true)}
  end

  def handle_event("guests", _params, socket),
    do: {:noreply, assign(socket, loading?: false, guests: @invites)}

  def handle_event("no-guests", _params, socket), do: {:noreply, assign(socket, guests: [])}

  def handle_event("toggle_select", %{"id" => id}, socket) do
    id = String.to_integer(id)
    {:noreply, update(socket, :selected, &MapSet.symmetric_difference(&1, MapSet.new([id])))}
  end

  def handle_event("select_all_page", _params, %{assigns: assigns} = socket) do
    all = MapSet.new(assigns.invites, & &1.id)
    {:noreply, assign(socket, selected: if(assigns.selected == all, do: MapSet.new(), else: all))}
  end

  def handle_event("select_all_matching", _params, socket),
    do: {:noreply, assign(socket, selected: MapSet.new(socket.assigns.invites, & &1.id))}

  def handle_event("clear_selection", _params, socket),
    do: {:noreply, assign(socket, selected: MapSet.new())}

  def handle_event("withdraw", _params, socket) do
    {:noreply,
     socket
     |> update(:invites, fn invites ->
       Enum.reject(invites, &(&1.id in socket.assigns.selected))
     end)
     |> assign(selected: MapSet.new())}
  end

  def handle_event("visit", _params, socket) do
    id = socket.assigns.visits + 1
    {:noreply, socket |> assign(visits: id) |> stream_insert(:visits, visit(id), at: 0)}
  end

  def handle_event("restore", _params, socket), do: {:noreply, assign(socket, invites: @invites)}
end
