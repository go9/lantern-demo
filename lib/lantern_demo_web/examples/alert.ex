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
    <.alert color="danger" title="Payment failed" description="The bank said no." />
    <.alert title="This project is archived" />
  </.stack>
  """

  example :edge,
          "What holds up the page",
          "A card with a colored edge, room for a longer text, and what to do about it.",
          ~S"""
          <.stack gap="sm">
            <.alert variant="edge" color="danger" title="Why the order stopped" description="Nothing was sent, and nothing was charged.">
              Two things are missing.
              <ol style="margin: 0; padding-inline-start: 1.25rem; list-style: decimal">
                <li>The street has no number.</li>
                <li>The phone number has nine digits.</li>
              </ol>
              <:actions>
                <.button size="sm" variant="solid">Change the address</.button>
                <.button size="sm" variant="ghost">Cancel the order</.button>
              </:actions>
            </.alert>
            <.alert variant="edge" color="warning" title="Waiting for the courier">The pickup was planned for 14:00.</.alert>
          </.stack>
          """

  example :quiet,
          "What waits for people",
          "A light fill without a border, above a list: what waits, and the button for it.",
          ~S"""
          <.alert variant="quiet" color="info">
            <strong>Two orders wait for you.</strong> The oldest is from Monday.
            <:actions>
              <.button size="sm" variant="ghost">Show both</.button>
              <.button size="sm" variant="solid">Open the oldest</.button>
            </:actions>
          </.alert>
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
            closable
            on_close="hide-tip"
          />
          <.button :if={!@tip} size="sm" phx-click="show-tip">Show the tip again</.button>
          """

  example :line,
          "On one line",
          "Without a title it is one line, with its button at the end.",
          ~S"""
          <.stack gap="sm">
            <.alert color="warning">
              You see an older version.
              <:actions><.button size="sm" phx-click="show-tip">Show the newest</.button></:actions>
            </.alert>
            <.alert color="danger">2 of 14 orders could not be archived.</.alert>
          </.stack>
          """

  def init(socket), do: assign(socket, paid: false, tip: true)

  def handle_event("add-card", _params, socket), do: {:noreply, assign(socket, paid: true)}
  def handle_event("undo-card", _params, socket), do: {:noreply, assign(socket, paid: false)}
  def handle_event("hide-tip", _params, socket), do: {:noreply, assign(socket, tip: false)}
  def handle_event("show-tip", _params, socket), do: {:noreply, assign(socket, tip: true)}
end
