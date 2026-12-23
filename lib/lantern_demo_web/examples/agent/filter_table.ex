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
    <:filter value="progress" color={6}>In progress</:filter>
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

  @keyboard [
    {["Tab"], "Goes to the next chip, then to the table, which scrolls with the arrows."}
  ]
  @accessibility [
    "The chips are buttons that say whether they are pressed.",
    "Rows that are folded away are hidden from screen readers and from Tab."
  ]

  def handle_event("filter", %{"status" => status}, socket),
    do: {:noreply, play(socket, :tasks, [{0, status: status}])}

  defp finished(id), do: for(t <- @tasks, do: if(t.id == id, do: %{t | status: "done"}, else: t))
end
