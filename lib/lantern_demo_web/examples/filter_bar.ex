defmodule LanternDemoWeb.Examples.FilterBar do
  @moduledoc false
  use LanternDemoWeb.Site.Example

  example :tickets,
          "Filters of a list",
          "A filter with several values stays open. The × takes a filter away.",
          ~S"""
          <.filter_bar id="tickets" on_change="filter">
            <:filter
              key="status"
              label="Status"
              options={["Open", "In progress", "Waiting", "Closed"]}
              value={@filters["status"]}
              multiple
            />
            <:filter
              key="label"
              label="Label"
              options={[
                %{label: "Bug", value: "bug", count: 12},
                %{label: "Idea", value: "idea", count: 7},
                %{label: "Question", value: "question", count: 3}
              ]}
              value={@filters["label"]}
              multiple
            />
            <:filter
              key="owner"
              label="Owner"
              options={["Mira Okafor", "Jonas Weber", "Priya Nair"]}
              value={@filters["owner"]}
            />
            <:icon :let={option} key="owner">
              <.avatar initials={String.first(option.label)} size="xs" />
            </:icon>
          </.filter_bar>
          """

  example :own_label, "Your own word", "The button can say what it adds.", ~S"""
  <.filter_bar on_change="filter" label="Add a condition">
    <:filter key="country" label="Country" options={["France", "Japan", "Peru"]} />
  </.filter_bar>
  """

  example :one, "One filter", "With a single value the list closes after the choice.", ~S"""
  <.filter_bar id="shifts" on_change="filter">
    <:filter
      key="shift"
      label="Shift"
      options={[{"Early", "early"}, {"Late", "late"}, {"Night", "night"}]}
      value={@filters["shift"]}
    />
  </.filter_bar>
  """

  @keyboard [
    {["↑", "↓"], "Move through the list. Typing filters it."},
    {["Enter"], "Open the filter, or choose the value."},
    {["Backspace"], "In the empty field: back to all filters."},
    {["Esc"], "Back to all filters, then close."}
  ]
  @accessibility [
    "The focus stays in the field, and a screen reader hears the marked option.",
    "The button of a chip says which filter it removes, and the focus goes on to the bar."
  ]

  def init(socket),
    do: assign(socket, filters: %{"status" => ["Open", "Waiting"], "shift" => ["late"]})

  def handle_event("filter", %{"key" => key, "value" => ""}, socket),
    do: {:noreply, update(socket, :filters, &Map.delete(&1, key))}

  def handle_event("filter", %{"key" => key, "value" => value}, socket)
      when key in ~w(owner shift),
      do: {:noreply, update(socket, :filters, &Map.put(&1, key, [value]))}

  def handle_event("filter", %{"key" => key, "value" => value}, socket) do
    values = socket.assigns.filters[key] || []
    values = if value in values, do: values -- [value], else: values ++ [value]
    {:noreply, update(socket, :filters, &Map.put(&1, key, values))}
  end
end
