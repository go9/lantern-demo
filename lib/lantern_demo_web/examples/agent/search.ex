defmodule LanternDemoWeb.Examples.Agent.Search do
  @moduledoc false
  use LanternDemoWeb.Site.Example

  @flavors ~w(Pistachio Peach Mint Mango Vanilla Coffee Cherry Coconut)

  example :commands, "Commands", "It filters while you type. Choose one to fill the field.", ~S"""
  <.search id="commands" label="Search flavors" placeholder="Search flavors…">
    <:result>Forecast summer demand</:result>
    <:result>Find waffle cone suppliers</:result>
    <:result>Compare seasonal flavors</:result>
    <:result>Draft flavor launch plan</:result>
    <:result>Check cold-chain status</:result>
    <:result>Audit sugar costs</:result>
    <:result>Retire low sellers</:result>
  </.search>
  """

  example :recent, "Results that come in", "New ones fade in, the rest stays.", ~S"""
  <.search
    id="recent"
    placeholder="Search chats"
    on_select="open"
    empty="No chats yet"
    hint="They show here once they start"
  >
    <:result :for={title <- @recent.titles} value={title}>{title}</:result>
  </.search>
  """

  script(:recent, [
    {0, titles: []},
    {900, titles: ["Supplier records"]},
    {500, titles: ["Supplier records", "Flavor page ticket"]},
    {500, titles: ["Supplier records", "Flavor page ticket", "Workload summary"]}
  ])

  example :server,
          "Search on the server",
          "Your event gets the query, and results can be links.",
          ~S"""
          <.search
            id="server"
            label="Search the menu"
            placeholder="Search the menu"
            on_search="find"
            empty="Not on the menu"
            hint="Try peach or mint"
          >
            <:result :for={flavor <- @found} patch={"?flavor=" <> flavor}>{flavor}</:result>
          </.search>
          """

  @keyboard [
    {["↓", "↑"], "Goes through the results. The focus stays in the field."},
    {["Enter"], "Takes the highlighted result."},
    {["Esc"], "Empties the field."}
  ]
  @accessibility [
    "Screen readers hear the highlighted result, and once that nothing was found."
  ]

  def init(socket), do: assign(socket, found: Enum.take(@flavors, 4))

  def handle_event("find", %{"query" => query}, socket) do
    found = Enum.filter(@flavors, &String.contains?(String.downcase(&1), String.downcase(query)))
    {:noreply, assign(socket, found: Enum.take(found, 4))}
  end

  def handle_event("open", %{"value" => title}, socket),
    do: {:noreply, LanternUI.send_toast(socket, :info, "Opened #{title}.")}
end
