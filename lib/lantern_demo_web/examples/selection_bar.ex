defmodule LanternDemoWeb.Examples.SelectionBar do
  @moduledoc false
  use LanternDemoWeb.Site.Example

  example :list,
          "With a list",
          "It stays at the bottom of the window while the list scrolls.",
          ~S"""
          <.stack>
            <form id="orders" phx-change="pick">
              <.checkbox
                :for={order <- @orders}
                id={"order-#{order}"}
                name={"picked[#{order}]"}
                label={"Order #{order}"}
                checked={order in @picked}
              />
            </form>
            <.selection_bar count={length(@picked)} on_clear="none" on_all="all">
              <.button size="sm" phx-click="archive">Archive</.button>
            </.selection_bar>
          </.stack>
          """

  example :when, "Only while something is picked", "Write the condition on it.", ~S"""
  <.selection_bar :if={@picked != []} count={length(@picked)} on_clear="none">
    <.button size="sm" phx-click="archive">Archive</.button>
  </.selection_bar>
  <p :if={@picked == []}>Pick an order above.</p>
  """

  example :top, "Above the list", "With position top it stays under the head of the page.", ~S"""
  <.selection_bar position="top" count={2} on_clear="none">
    <.button size="sm">Move</.button>
    <.button size="sm" color="danger">Delete</.button>
  </.selection_bar>
  """

  @accessibility [
    "Screen readers hear how many are picked when that changes.",
    "While nothing is picked its buttons are off, and stay in their place."
  ]

  def init(socket), do: assign(socket, orders: Enum.to_list(1041..1045), picked: [])

  # A form sends no `picked` when no box is checked.
  def handle_event("pick", params, socket) do
    picked = for order <- socket.assigns.orders, params["picked"]["#{order}"] == "true", do: order
    {:noreply, assign(socket, picked: picked)}
  end

  def handle_event("none", _params, socket), do: {:noreply, assign(socket, picked: [])}

  def handle_event("all", _params, socket),
    do: {:noreply, assign(socket, picked: socket.assigns.orders)}

  def handle_event("archive", _params, socket) do
    %{orders: orders, picked: picked} = socket.assigns
    {:noreply, assign(socket, orders: orders -- picked, picked: [])}
  end
end
