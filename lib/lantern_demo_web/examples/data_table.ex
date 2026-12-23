defmodule LanternDemoWeb.Examples.DataTable do
  @moduledoc false
  use LanternDemoWeb.Site.Example

  @people ~w(Priya Tom Lena Marcus Sofia Dan Aiko Elif)
  @orders (for i <- 1..57 do
             %{
               id: 1048 - i,
               customer: Enum.at(@people, rem(i * 5, 8)),
               status: Enum.at(~w(paid shipped refunded), rem(i * 7, 3)),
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
            show_checkboxes={false}
          >
            <:filter field={:status} label="Status" options={~w(paid shipped refunded)} />
            <:col :let={order} label="Order" field={:id} sortable>#{order.id}</:col>
            <:col :let={order} label="Customer" field={:customer} sortable>{order.customer}</:col>
            <:col :let={order} label="Status" field={:status}>
              <.badge>{order.status}</.badge>
            </:col>
            <:col :let={order} label="Total" field={:total} sortable>${order.total}</:col>
            <:empty>No order matches.</:empty>
          </.data_table>
          """

  example :select,
          "Select and act",
          "The server keeps the selection. Actions show up when something is selected.",
          ~S"""
          <.data_table
            id="invites"
            rows={@invites}
            meta={@one_page}
            path="/components/data-table"
            pagination={false}
            selected_ids={@selected}
          >
            <:col :let={invite} label="Invite">{invite.email}</:col>
            <:col :let={invite} label="Role">{invite.role}</:col>
            <:bulk_action label="Withdraw" icon="trash" event="withdraw" />
            <:empty>
              No open invites. <.button size="sm" phx-click="restore">Bring them back</.button>
            </:empty>
          </.data_table>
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
            show_checkboxes={false}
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

  @invites [
    %{id: 1, email: "nina@example.com", role: "Member"},
    %{id: 2, email: "ben@example.com", role: "Viewer"},
    %{id: 3, email: "carla@example.com", role: "Admin"}
  ]

  def init(socket) do
    assign(socket,
      invites: @invites,
      selected: MapSet.new(),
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
      for {_, %{"field" => field, "value" => value}} <- params["filters"] || %{},
          do: {field, value}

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

  defp match(order, {"customer", name}),
    do: String.contains?(String.downcase(order.customer), String.downcase(name))

  defp match(order, {"status", status}), do: status in ["", order.status]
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

  def handle_event("restore", _params, socket), do: {:noreply, assign(socket, invites: @invites)}
end
