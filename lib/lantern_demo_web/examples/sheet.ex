defmodule LanternDemoWeb.Examples.Sheet do
  @moduledoc false
  use LanternDemoWeb.Site.Example, stage: "row"

  example :filters, "Filters", "The page stays in view while people change it.", ~S"""
  <.button phx-click={LanternUI.open_dialog("filters")}><.icon name="funnel" /> Filters</.button>
  <span>{if @show == [], do: "Nothing shown", else: "Shows " <> Enum.join(@show, " and ")}</span>
  <.sheet id="filters" title="Filters">
    <form id="filters-form" phx-change="filter">
      <.stack gap="sm">
        <.checkbox
          :for={s <- ~w(open closed)}
          id={"show-#{s}"}
          name={s}
          label={String.capitalize(s)}
          checked={s in @show}
        />
      </.stack>
    </form>
    <:footer><.button phx-click={LanternUI.close_dialog("filters")}>Done</.button></:footer>
  </.sheet>
  """

  example :details, "Details of a row", "Fill it on the server, then open it.", ~S"""
  <.button :for={name <- ~w(web api)} phx-click="service" phx-value-name={name}>{name}</.button>
  <.sheet id="service" title={@service}>
    <.description_list layout="inline" columns={1}>
      <:item label="Machines">3</:item>
      <:item label="Version">4f1c2ab</:item>
    </.description_list>
  </.sheet>
  """

  example :sides, "Other sides", "Left for navigation, bottom for actions on a phone.", ~S"""
  <.button :for={side <- ~w(left top bottom)} phx-click={LanternUI.open_dialog("sheet-#{side}")}>{side}</.button>
  <.sheet
    :for={side <- ~w(left top bottom)}
    id={"sheet-#{side}"}
    title={"From the #{side}"}
    placement={side}
  >
    Press Escape to close it.
  </.sheet>
  """

  @keyboard [
    {["Tab"], "Move inside the sheet."},
    {["Esc"], "Close it. The focus goes back to the button."}
  ]

  def init(socket), do: assign(socket, show: ["open"], service: "web")

  def handle_event("filter", params, socket),
    do: {:noreply, assign(socket, show: Enum.filter(~w(open closed), &(params[&1] == "true")))}

  def handle_event("service", %{"name" => name}, socket),
    do: {:noreply, socket |> assign(service: name) |> LanternUI.open_dialog("service")}
end
