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
            name="assignee"
            label="Assignee"
            value={2}
            options={[{"Priya Shah", 1}, {"Tom Becker", 2}, {"Lena Fischer", 3}]}
          />
          """

  example :option,
          "More than a label",
          "The option slot draws each option. The input shows the label.",
          ~S"""
          <.autocomplete
            name="airport"
            label="From"
            options={[{"Lisbon", "LIS"}, {"New York, John F. Kennedy International", "JFK"}, {"Oslo", "OSL"}]}
          >
            <:inner_prefix><.icon name="magnifying-glass" /></:inner_prefix>
            <:option :let={{city, code}}><.badge>{code}</.badge> {city}</:option>
          </.autocomplete>
          """

  example :empty, "Nothing found", "Use the empty slot to offer a way on.", ~S"""
  <.autocomplete
    name="tag"
    label="Tag"
    options={~w(billing design urgent)}
    placeholder="Type “legal”"
  >
    <:empty_state>
      No such tag. <.button size="sm" phx-click="create-tag">Create it</.button>
    </:empty_state>
  </.autocomplete>
  """

  example :states, "Error and disabled", "An error takes the place of the help text.", ~S"""
  <.autocomplete
    name="owner"
    label="Owner"
    options={~w(Priya Tom Lena)}
    errors={["A project needs an owner."]}
  />
  <.autocomplete name="team" label="Team" value="Design" options={~w(Design Sales)} disabled />
  """

  @keyboard [
    {["↓"], "Open the list, or go to the next option."},
    {["Enter"], "Choose the marked option. After typing that is the first one."},
    {["Esc"], "Close the list and put the chosen option back."}
  ]

  @accessibility [
    "It is a text input that says which option is marked. Focus stays in it.",
    "The label names it. Without a label, pass aria-label.",
    "Emptying the input clears it, so the clear button is not a tab stop."
  ]

  def init(socket), do: assign(socket, customers: @customers)

  def handle_event("find-customer", %{"query" => query}, socket) do
    query = String.downcase(query)
    found = Enum.filter(@customers, &String.contains?(String.downcase(&1), query))
    {:noreply, assign(socket, customers: found)}
  end
end
