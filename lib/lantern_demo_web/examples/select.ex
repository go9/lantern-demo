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
          "The list stays open and the button shows how many are chosen.",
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
  <.select name="small" aria-label="Small" options={~w(Small)} value="Small" size="sm" />
  <.select name="medium" aria-label="Medium" options={~w(Medium)} value="Medium" />
  <.select name="large" aria-label="Large" options={~w(Large)} value="Large" size="lg" />
  """

  @keyboard [
    {["Enter"], "Open the list, or choose the marked option."},
    {["↓"], "Open the list, or go to the next option."},
    {["A–Z"], "Go to the option that starts with what you type."},
    {["Delete"], "Clear a clearable select."},
    {["Esc"], "Close the list without a change."}
  ]

  @accessibility [
    "It is a button that opens a listbox. With a search box it opens a dialog that holds both.",
    "The label names it. Without a label, pass aria-label.",
    "The clear button is for the pointer and is not a tab stop. The keyboard has Delete."
  ]

  def init(socket),
    do: assign(socket, role: "member", help: help("member"), notify: ["Orders", "Refunds"])

  def handle_event("role", %{"role" => role}, socket),
    do: {:noreply, assign(socket, role: role, help: help(role))}

  # A form sends no `notify` when nothing is chosen.
  def handle_event("notify", params, socket),
    do: {:noreply, assign(socket, notify: params["notify"] || [])}

  defp help("admin"), do: "Can invite people and change the plan."
  defp help("member"), do: "Can create and edit projects."
  defp help(_), do: "Can look, but not change anything."
end
