defmodule LanternDemoWeb.Examples.ActionBar do
  @moduledoc false
  use LanternDemoWeb.Site.Example

  example :order,
          "Actions of an order",
          "The most important ones are buttons, and the menu has all of them. A wider bar shows more.",
          ~S"""
          <.action_bar
            id="order-actions"
            actions={[
              %{id: "ship", label: "Ship", icon: "check", priority: 2, "phx-click": "ship"},
              %{id: "print", label: "Print", icon: "printer", priority: 1, "phx-click": "print"},
              %{id: "refund", label: "Refund", enabled: false, disabled_reason: "Not paid yet"},
              %{id: "delete", label: "Delete", destructive: true, "phx-click": "delete"}
            ]}
          />
          """

  example :notice,
          "With news",
          "A line next to the buttons. This one is closed by the server.",
          ~S"""
          <.action_bar
            id="late-order"
            notice={%{id: "late", color: "warning", title: "Late", body: "It was due yesterday."}}
            dismissed={@dismissed}
            on_dismiss="dismiss"
            actions={[%{id: "call", label: "Call the customer", "phx-click": "call"}]}
          />
          <.button :if={@dismissed} size="sm" phx-click="show">Show the notice again</.button>
          """

  example :menu, "Only in the menu", "For an action that should not be one click away.", ~S"""
  <.action_bar
    id="project-actions"
    actions={[
      %{id: "rename", label: "Rename", "phx-click": "rename"},
      %{id: "archive", label: "Archive", promotable: false, "phx-click": "archive"}
    ]}
  />
  """

  @keyboard [
    {"Tab", "Goes to a button, and then to the menu."},
    {"Enter", "Runs an action, or opens the menu."},
    {"Arrow keys", "Move in the menu."}
  ]
  @accessibility [
    "An action that is off says why in the menu.",
    "On a narrow bar a button with an icon keeps its name for screen readers."
  ]

  def init(socket), do: assign(socket, dismissed: false)
  def handle_event("dismiss", _params, socket), do: {:noreply, assign(socket, dismissed: true)}
  def handle_event("show", _params, socket), do: {:noreply, assign(socket, dismissed: false)}
end
