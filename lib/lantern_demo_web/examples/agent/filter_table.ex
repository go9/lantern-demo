defmodule LanternDemoWeb.Examples.Agent.FilterTable do
  @moduledoc false
  use LanternDemoWeb.Site.Example

  @tasks [
    %{id: 1, name: "Restock mango sorbet", date: "Dec 03", status: "todo", owner: "Mango Moon"},
    %{
      id: 2,
      name: "Churn black sesame",
      date: "Sep 22",
      status: "progress",
      owner: "Kumo Creamery"
    },
    %{id: 3, name: "Print summer menu", date: "Jan 02", status: "todo", owner: "Coral Coast"},
    %{
      id: 4,
      name: "Taste-test batch 42",
      date: "Nov 08",
      status: "progress",
      owner: "Maple Orbit"
    },
    %{id: 5, name: "Order waffle cones", date: "Apr 14", status: "done", owner: "Aurora Scoops"}
  ]

  example :tasks, "Tasks", "Rows fold away when their status is not the chosen one.", ~S"""
  <.filter_table
    id="tasks"
    label="Tasks"
    rows={@tasks.rows}
    value={@tasks.status}
    on_change="filter"
    style="max-width: 420px"
  >
    <:filter value="todo" color="warning">To do</:filter>
    <:filter value="progress" color="cyan">In progress</:filter>
    <:filter value="done" color="success">Completed</:filter>
    <:col :let={task} label="Task name" width="1.3fr">{task.name}</:col>
    <:col :let={task} label="Date" width="0.6fr">{task.date}</:col>
    <:col label="Status" width="0.95fr" />
    <:col :let={task} label="Advisor" width="0.9fr">{task.owner}</:col>
  </.filter_table>
  """

  script(:tasks, [
    {0, rows: @tasks, status: nil},
    {1200, status: "progress"},
    {1400, rows: finished(4)},
    {1400, status: nil}
  ])

  example :loaded,
          "Counts from the server",
          "Load one status at a time and say how many there are.",
          ~S"""
          <.filter_table id="loaded" label="Orders" rows={@orders} value={@paid} on_change="load">
            <:filter value="open" color="warning" count={1204}>Open</:filter>
            <:filter value="paid" color="success" count={38}>Paid</:filter>
            <:col :let={order} label="Order">{order.name}</:col>
            <:col label="Status" />
          </.filter_table>
          """

  example :cells, "Anything in a cell", "A cell takes links and buttons too.", ~S"""
  <.filter_table id="people" label="People" rows={@people} on_change="show" value={@role}>
    <:filter value="chef" color={4}>Chefs</:filter>
    <:filter value="buyer" color={3}>Buyers</:filter>
    <:col :let={person} label="Name"><.entity_chip name={person.name} color="accent" /></:col>
    <:col :let={person} label="Orders" width="0.5fr">{person.orders}</:col>
    <:col :let={person} label="Role" width="0.5fr">
      <.link phx-click="open" phx-value-id={person.id} href="#">{person.status}</.link>
    </:col>
  </.filter_table>
  """

  @keyboard [
    {["Tab"], "Goes to the next chip, then to the table, which scrolls with the arrows."}
  ]
  @accessibility [
    "The chips are buttons that say whether they are pressed.",
    "Rows that are folded away are hidden from screen readers and from Tab."
  ]

  def init(socket) do
    assign(socket,
      paid: "open",
      orders: orders("open"),
      role: nil,
      people: [
        %{id: 1, name: "Ada Lovelace", orders: 12, status: "chef"},
        %{id: 2, name: "Grace Hopper", orders: 31, status: "buyer"},
        %{id: 3, name: "Alan Turing", orders: 7, status: "chef"}
      ]
    )
  end

  def handle_event("load", %{"status" => status}, socket),
    do: {:noreply, assign(socket, paid: status, orders: orders(status))}

  def handle_event("show", %{"status" => role}, socket),
    do: {:noreply, assign(socket, role: role)}

  def handle_event("filter", %{"status" => status}, socket),
    do: {:noreply, play(socket, :tasks, [{0, status: status}])}

  defp orders(""), do: orders("open") ++ orders("paid")

  defp orders(status) do
    names = %{"open" => ["Waffle cones", "Vanilla beans"], "paid" => ["Paper cups"]}
    for name <- names[status], do: %{id: name, name: name, status: status}
  end

  defp finished(id), do: for(t <- @tasks, do: if(t.id == id, do: %{t | status: "done"}, else: t))
end
