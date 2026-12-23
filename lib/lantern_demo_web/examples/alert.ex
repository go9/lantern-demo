defmodule LanternDemoWeb.Examples.Alert do
  @moduledoc false
  use LanternDemoWeb.Site.Example

  example :title, "With a way out", "Say what happened and give the button that solves it.", ~S"""
  <.alert :if={!@paid} color="warning" title="Your card expires this month">
    Add a new one to keep the Team plan.
    <p><.button size="sm" phx-click="add-card">Add a card</.button></p>
  </.alert>
  <.alert :if={@paid} color="success" title="Card added">
    The next invoice uses it. <.button size="sm" phx-click="undo-card">Undo</.button>
  </.alert>
  """

  example :colors, "Colors", "Color says how serious it is.", ~S"""
  <.stack gap="sm">
    <.alert color="info" title="Maintenance on Sunday, 02:00 to 03:00" />
    <.alert color="success" title="Import finished" />
    <.alert color="danger" title="Payment failed" subtitle="The bank said no." />
    <.alert title="This project is archived" />
  </.stack>
  """

  example :dismiss,
          "Closable",
          "Only for messages people may miss. The server can remember the choice.",
          ~S"""
          <.alert
            :if={@tip}
            id="tip"
            color="info"
            title="Press ⌘K to search"
            hide_close={false}
            on_close="hide-tip"
          />
          <.button :if={!@tip} size="sm" phx-click="show-tip">Show the tip again</.button>
          """

  def init(socket), do: assign(socket, paid: false, tip: true)

  def handle_event("add-card", _params, socket), do: {:noreply, assign(socket, paid: true)}
  def handle_event("undo-card", _params, socket), do: {:noreply, assign(socket, paid: false)}
  def handle_event("hide-tip", _params, socket), do: {:noreply, assign(socket, tip: false)}
  def handle_event("show-tip", _params, socket), do: {:noreply, assign(socket, tip: true)}
end
