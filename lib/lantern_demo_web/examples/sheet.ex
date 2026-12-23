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

  example :beside,
          "Beside the page",
          "The page stays in use. Pick another ticket while the sheet is open.",
          ~S"""
          <nav aria-label="Tickets">
            <.list_row
              :for={{id, title} <- [{"T-12", "Label printer is offline"}, {"T-13", "Refund twice"}]}
              identifier={id}
              title={title}
              href={"##{id}"}
              selected={@ticket == id}
              phx-click="ticket"
              phx-value-id={id}
            />
          </nav>
          <.sheet
            id="ticket"
            title={@ticket}
            open={@ticket != nil}
            on_close={JS.push("close-ticket")}
            modal={false}
          >
            The details of {@ticket}.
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
    {["Tab"], "Move inside the sheet. With modal={false} it also leaves it."},
    {["Esc"], "Close it. The focus goes back to the button."}
  ]

  def init(socket), do: assign(socket, show: ["open"], service: "web", ticket: nil)

  def handle_event("filter", params, socket),
    do: {:noreply, assign(socket, show: Enum.filter(~w(open closed), &(params[&1] == "true")))}

  def handle_event("service", %{"name" => name}, socket),
    do: {:noreply, socket |> assign(service: name) |> LanternUI.open_dialog("service")}

  def handle_event("ticket", %{"id" => id}, socket), do: {:noreply, assign(socket, ticket: id)}
  def handle_event("close-ticket", _params, socket), do: {:noreply, assign(socket, ticket: nil)}
end
