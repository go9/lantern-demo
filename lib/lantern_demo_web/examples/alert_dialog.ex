defmodule LanternDemoWeb.Examples.AlertDialog do
  @moduledoc false
  use LanternDemoWeb.Site.Example, stage: "row"

  example :delete,
          "Before deleting",
          "Name the thing and the result. The buttons say what they do.",
          ~S"""
          <.button color="danger" phx-click={LanternUI.open_dialog("delete-project")} disabled={@deleted}>
            {if @deleted, do: "Website is deleted", else: "Delete Website"}
          </.button>
          <.alert_dialog id="delete-project">
            <:title>Delete Website?</:title>
            <:description>Its 12 tickets are deleted too. This cannot be undone.</:description>
            <:cancel>
              <.button phx-click={LanternUI.close_dialog("delete-project")}>Keep it</.button>
            </:cancel>
            <:action>
              <.button variant="solid" color="danger" phx-click="delete-project">Delete</.button>
            </:action>
          </.alert_dialog>
          """

  example :confirm,
          "Type the name",
          "For what cannot come back at all. The button unlocks when the name is right, and the server checks it again.",
          ~S"""
          <.button color="danger" phx-click={LanternUI.open_dialog("delete-workspace")}>Delete Acme</.button>
          <.alert_dialog
            id="delete-workspace"
            confirm="Acme"
            on_confirm="delete-workspace"
            error={@delete_error}
          >
            <:title>Delete Acme?</:title>
            <:description>All 40 projects and their files are deleted too.</:description>
            <:cancel>
              <.button phx-click={LanternUI.close_dialog("delete-workspace")}>Keep it</.button>
            </:cancel>
            <:action><.button variant="solid" color="danger">Delete</.button></:action>
          </.alert_dialog>
          """

  example :server,
          "From the server",
          "The server can ask too, with LanternUI.open_dialog(socket, id).",
          ~S"""
          <.button phx-click="leave">Leave the team</.button>
          <.alert_dialog id="last-admin">
            <:title>You are the last admin</:title>
            <:description>Make someone else an admin first.</:description>
            <:cancel><.button phx-click={LanternUI.close_dialog("last-admin")}>Stay</.button></:cancel>
            <:action>
              <.button variant="solid" navigate="/components/radio">Choose an admin</.button>
            </:action>
          </.alert_dialog>
          """

  example :calm, "Not every question is red", "Use the normal button when nothing is lost.", ~S"""
  <.button phx-click={LanternUI.open_dialog("publish")}>Publish</.button>
  <.alert_dialog id="publish">
    <:title>Publish to 1,284 people?</:title>
    <:description>They get an email in the next minute.</:description>
    <:cancel><.button phx-click={LanternUI.close_dialog("publish")}>Not yet</.button></:cancel>
    <:action>
      <.button variant="solid" phx-click={JS.push("publish") |> LanternUI.close_dialog("publish")}>Publish</.button>
    </:action>
  </.alert_dialog>
  """

  @keyboard [
    {["Esc"], "Close it without doing anything."},
    {["Tab"],
     "Move between the two buttons. The safe one has the focus first, or the field when there is one."}
  ]

  def init(socket), do: assign(socket, deleted: false, delete_error: nil)

  def handle_event("delete-project", _params, socket),
    do: {:noreply, socket |> assign(deleted: true) |> LanternUI.close_dialog("delete-project")}

  # This demo always refuses, so you can see the error.
  def handle_event("delete-workspace", %{"confirm" => "Acme"}, socket),
    do: {:noreply, assign(socket, delete_error: "One invoice is still open. Pay it first.")}

  def handle_event("leave", _params, socket),
    do: {:noreply, LanternUI.open_dialog(socket, "last-admin")}
end
