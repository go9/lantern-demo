defmodule LanternDemoWeb.Examples.Breadcrumb do
  @moduledoc false
  use LanternDemoWeb.Site.Example

  example :items, "Path", "The last step is the page people are on, so it is not a link.", ~S"""
  <.breadcrumb
    home="/"
    items={[%{label: "Components", path: "/components"}, %{label: "Breadcrumb", path: nil}]}
  />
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

  @folders ["Files", "Invoices", "2026", "December", "Paid", "Exports"]

  def init(socket), do: assign(socket, path: Enum.take(@folders, 5))

  def handle_event("open", %{"prefix" => depth}, socket),
    do: {:noreply, assign(socket, path: Enum.take(@folders, String.to_integer(depth)))}

  def handle_event("deeper", _params, socket),
    do: {:noreply, assign(socket, path: Enum.take(@folders, length(socket.assigns.path) + 1))}
end
