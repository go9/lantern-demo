defmodule LanternDemoWeb.Examples.Autocomplete do
  @moduledoc false
  use LanternDemoWeb.Site.Example, stage: "narrow"

  @customers [
    "Aiko Tanaka",
    "Ben Walsh",
    "Carla Mendes",
    "Dan Okafor",
    "Elif Demir",
    "Lena Fischer",
    "Marcus Hill",
    "Nina Petrova",
    "Priya Shah",
    "Sofia Rossi",
    "Tom Becker",
    "Yusuf Ali"
  ]

  example :server,
          "Search on the server",
          "The server gets what people type and sends the options back.",
          ~S"""
            <.autocomplete
              id="customer"
              name="customer"
              label="Customer"
              options={@customers}
              on_search="find-customer"
              placeholder="Try “an”"
              clearable
            />
          """

  example :static,
          "Search in the browser",
          "Pass all options when there are few. No request is made.",
          ~S"""
            <.autocomplete
              id="assignee"
              name="assignee"
              label="Assignee"
              options={[{"Priya Shah", 1}, {"Tom Becker", 2}, {"Lena Fischer", 3}]}
              open_on_focus
            />
          """

  example :empty, "Nothing found", "Use the empty slot to offer a way on.", ~S"""
  <.autocomplete id="tag" name="tag" label="Tag" options={~w(billing design urgent)} placeholder="Type “legal”">
    <:empty_state>
      <p class="pad">No such tag. <.button size="sm" phx-click="create-tag">Create it</.button></p>
    </:empty_state>
  </.autocomplete>
  """

  @keyboard [
    {["↓"], "Go to the next option."},
    {["Enter"], "Choose the marked option."},
    {["Esc"], "Close the list."}
  ]

  def init(socket), do: assign(socket, customers: @customers)

  def handle_event("find-customer", %{"query" => query}, socket) do
    query = String.downcase(query)
    found = Enum.filter(@customers, &String.contains?(String.downcase(&1), query))
    {:noreply, assign(socket, customers: found)}
  end
end
