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

  def init(socket) do
    socket
    |> stream(:visits, [visit(1), visit(2)])
    |> assign(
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

  def params(params, socket) do
    filters =
      for {_, %{"field" => field, "value" => value} = filter} <- params["filters"] || %{},
          do: {field, filter["op"], value}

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
        params: Map.take(params, ~w(filters order_by order_directions page_size)),
        current_page: page,
        total_pages: pages,
        page_size: size,
        total_count: length(found)
      }
    )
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
