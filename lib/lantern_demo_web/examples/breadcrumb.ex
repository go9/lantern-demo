defmodule LanternDemoWeb.Examples.Breadcrumb do
  @moduledoc false
  use LanternDemoWeb.Site.Example

  example :items, "Path", "The last step is the page people are on, so it is not a link.", ~S"""
  <.breadcrumb
    home="/"
    items={[%{label: "Components", path: "/components"}, %{label: "Breadcrumb", path: nil}]}
  />
  """

  example :menu,
          "Switch a step",
          "The name is a link to that step, and the button beside it lists the others.",
          ~S"""
          <.breadcrumb id="where" aria_label="Workspace">
            <:item name="customer" navigate="/components">{@customer}</:item>
            <:item name="project" navigate="/components">{@project}</:item>
            <:item>Invoices</:item>
            <:menu for="customer" label={"Switch customer: #{@customer}"}>
              <.list_rows label="Customers" size="sm">
                <.list_row
                  :for={{name, projects} <- @customers}
                  title={name}
                  description={"#{length(projects)} projects"}
                  selected={name == @customer}
                  patch={"/components/breadcrumb?customer=#{name}"}
                />
              </.list_rows>
            </:menu>
            <:menu for="project" label={"Switch project: #{@project}"}>
              <.list_rows label="Projects" size="sm">
                <.list_row
                  :for={name <- @customers[@customer]}
                  title={name}
                  selected={name == @project}
                  patch={"/components/breadcrumb?customer=#{@customer}&project=#{name}"}
                />
              </.list_rows>
            </:menu>
          </.breadcrumb>
          """

  example :slots,
          "Folders",
          "Use the item slot when a step runs an event. From five steps on, the middle folds into a menu.",
          ~S"""
          <.breadcrumb aria_label="Folder">
            <:item
              :for={{name, depth} <- Enum.with_index(@path, 1)}
              phx-click="open"
              phx-value-prefix={depth}
            >
              {name}
            </:item>
          </.breadcrumb>
          <p>
            <.button size="sm" phx-click="deeper" disabled={length(@path) == 6}>Open the next folder</.button>
          </p>
          """

  example :separator, "Separator", "Change the sign between the steps.", ~S"""
  <.breadcrumb
    separator="/"
    items={[%{label: "acme", path: "/components"}, %{label: "website", path: nil}]}
  />
  """

  @keyboard [
    {["Tab"], "Go through the links, and the button beside a step that has a menu."},
    {["Enter"], "Open the menu of a step. The focus moves into it."},
    {["Esc"], "Close it and go back to the button."}
  ]
  @accessibility [
    "Name what a menu switches and from what, such as “Switch project: Website”.",
    "The last step has aria-current, also when it has a menu."
  ]

  @customers %{"Acme" => ["Website", "Shop", "Warehouse"], "Globex" => ["App", "Intranet"]}
  @folders ["Files", "Invoices", "2026", "December", "Paid", "Exports"]

  def init(socket) do
    assign(socket,
      path: Enum.take(@folders, 5),
      customers: @customers,
      customer: "Acme",
      project: "Website"
    )
  end

  # The address says where people are. A new one closes the menu they chose it in.
  def params(%{"customer" => customer} = params, socket) when is_map_key(@customers, customer) do
    projects = @customers[customer]
    project = if params["project"] in projects, do: params["project"], else: hd(projects)

    socket
    |> assign(customer: customer, project: project)
    |> LanternUI.close("where-customer")
    |> LanternUI.close("where-project")
  end

  def params(_params, socket), do: socket

  def handle_event("open", %{"prefix" => depth}, socket),
    do: {:noreply, assign(socket, path: Enum.take(@folders, String.to_integer(depth)))}

  def handle_event("deeper", _params, socket),
    do: {:noreply, assign(socket, path: Enum.take(@folders, length(socket.assigns.path) + 1))}
end
