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
    no_results_text="No chats yet"
    description="They show here once they start"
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
            no_results_text="Not on the menu"
            description="Try peach or mint"
          >
            <:result :for={flavor <- @found} patch={"?flavor=" <> flavor}>{flavor}</:result>
          </.search>
          """

  example :groups,
          "Groups, in a popover",
          "To add things from a long list. With multiple it stays open.",
          ~S"""
          <.popover id="add-people">
            <.button><.icon name="plus" /> Add people</.button>
            <:content>
              <.search
                id="people"
                label="Find people"
                placeholder="Find people"
                on_select="add"
                no_results_text="Nobody left"
                multiple
              >
                <:result :for={{name, team} <- @people} value={name} group={team}>{name}</:result>
              </.search>
            </:content>
          </.popover>
          <p>{if @added == [], do: "Nobody added", else: Enum.join(@added, ", ")}</p>
          """

  @keyboard [
    {["↓", "↑"], "Goes through the results. The focus stays in the field."},
    {["Enter"], "Takes the highlighted result."},
    {["Esc"], "Empties the field."}
  ]
  @accessibility [
    "Screen readers hear the highlighted result, and once that nothing was found."
  ]

  def init(socket),
    do:
      assign(socket,
        found: Enum.take(@flavors, 4),
        added: [],
        people: [
          {"Ada Lund", "Design"},
          {"Tom Berg", "Design"},
          {"Lena Fox", "Sales"},
          {"Omar Diaz", "Sales"}
        ]
      )

  def handle_event("find", %{"query" => query}, socket) do
    found = Enum.filter(@flavors, &String.contains?(String.downcase(&1), String.downcase(query)))
    {:noreply, assign(socket, found: Enum.take(found, 4))}
  end

  def handle_event("add", %{"value" => name}, socket) do
    {:noreply,
     socket
     |> update(:added, &(&1 ++ [name]))
     |> update(:people, &Enum.reject(&1, fn {n, _} -> n == name end))}
  end

  def handle_event("open", %{"value" => title}, socket),
    do: {:noreply, LanternUI.send_toast(socket, :info, "Opened #{title}.")}
end
