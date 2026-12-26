defmodule LanternDemoWeb.Examples.Select do
  @moduledoc false
  use LanternDemoWeb.Site.Example, stage: "narrow"

  example :single, "One option", "It behaves like any field in a form.", ~S"""
  <form id="role-form" phx-change="role">
    <.select
      name="role"
      label="Role"
      value={@role}
      options={[{"Admin", "admin"}, {"Member", "member"}, {"Viewer", "viewer"}]}
      help_text={@help}
    />
  </form>
  """

  example :searchable,
          "Long lists",
          "Search finds the label and the keywords, such as a code you can scan. Try “B-07”.",
          ~S"""
          <.select
            name="location"
            label="Location"
            placeholder="Choose a location"
            options={[
              %{label: "North warehouse, aisle 12, shelf 4, bin 120", value: 1, keywords: ["N-12-4"]},
              %{label: "North warehouse, returns", value: 2, keywords: ["N-RET"]},
              %{label: "Shop floor", value: 3, keywords: ["A-01"]},
              %{label: "Attic", value: 4, keywords: ["B-07"]}
            ]}
            value={1}
            searchable
            clearable
          />
          """

  example :multiple,
          "Several options",
          "The list stays open. The button names what is chosen, and counts when that does not fit.",
          ~S"""
          <form id="notify-form" phx-change="notify">
            <.select
              name="notify"
              label="Tell me about"
              value={@notify}
              options={~w(Orders Refunds Deploys Tickets)}
              multiple
            />
          </form>
          <p>{if @notify == [], do: "Nothing chosen.", else: Enum.join(@notify, ", ")}</p>
          """

  example :native, "Native", "The browser's own list. Good on phones and in dense tables.", ~S"""
  <.select name="per_page" label="Rows per page" value={25} options={[10, 25, 50]} native />
  """

  example :states, "Error and disabled", "An error takes the place of the help text.", ~S"""
  <.select
    name="plan"
    label="Plan"
    options={~w(Free Team Business)}
    errors={["Choose a plan to go on."]}
  />
  <.select name="region" label="Region" value="Europe" options={~w(Europe Asia)} disabled />
  """

  example :sizes, "Sizes", "Use the size of the controls next to it.", ~S"""
  <.select
    :for={size <- ~w(xs sm md lg xl)}
    name={size}
    aria-label={"Size #{size}"}
    options={[size]}
    value={size}
    size={size}
  />
  """

  example :text,
          "As text",
          "For the values of a detail page: text until people point at it. The options have groups and a dot of their own.",
          ~S"""
          <.select
            id="task-state"
            name="task-state"
            aria-label="State"
            value={@state}
            variant="text"
            on_change="state"
            options={[
              {"Open", [%{label: "To do", value: "todo", color: "info"}, %{label: "Doing", value: "doing", color: "warning"}]},
              {"Closed", [%{label: "Done", value: "done", color: "success"}]}
            ]}
          >
            <:option :let={option}><.status_dot color={option.color}>{option.label}</.status_dot></:option>
          </.select>
          """

  example :wide_list,
          "A wider list",
          "A narrow button in a toolbar or a table, with options that need more room.",
          ~S"""
          <div style="width: 7rem">
            <.select
              id="size"
              name="size"
              aria-label="Size"
              value="s"
              size="sm"
              wide_list
              options={[
                %{label: "Small", value: "s", description: "1 CPU and 2 GB, for a test"},
                %{label: "Large", value: "l", description: "8 CPUs and 32 GB, for many visitors"}
              ]}
            />
          </div>
          """

  @keyboard [
    {["Enter"], "Open the list, or choose the marked option."},
    {["↓"], "Open the list, or go to the next option."},
    {["A–Z"], "Go to the option that starts with what you type."},
    {["Tab"], "Choose the marked option and go to the next field."},
    {["Delete"], "Clear a clearable select."},
    {["Esc"], "Close the list without a change."}
  ]

  @accessibility [
    "It is a button that opens a listbox. With a search box it opens a dialog that holds both.",
    "The label names it. Without a label, pass aria-label.",
    "The clear button is for the pointer and is not a tab stop. The keyboard has Delete."
  ]

  def init(socket),
    do:
      assign(socket,
        role: "member",
        help: help("member"),
        notify: ["Orders", "Refunds"],
        state: "todo"
      )

  def handle_event("role", %{"role" => role}, socket),
    do: {:noreply, assign(socket, role: role, help: help(role))}

  def handle_event("state", %{"value" => [state]}, socket),
    do: {:noreply, assign(socket, state: state)}

  # A form sends no `notify` when nothing is chosen.
  def handle_event("notify", params, socket),
    do: {:noreply, assign(socket, notify: params["notify"] || [])}

  defp help("admin"), do: "Can invite people and change the plan."
  defp help("member"), do: "Can create and edit projects."
  defp help(_), do: "Can look, but not change anything."
end
