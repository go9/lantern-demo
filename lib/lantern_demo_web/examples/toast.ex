defmodule LanternDemoWeb.Examples.Toast do
  @moduledoc false
  use LanternDemoWeb.Site.Example, stage: "row"

  example :send,
          "After an action",
          "Render the group once, in your layout. Then call LanternUI.send_toast(socket, :success, \"Changes saved.\") in an event.",
          ~S"""
          <.toast_group id="toasts" />
          <.button phx-click="save">Save changes</.button>
          """

  example :undo,
          "With an action",
          "Pass action: %{label: \"Undo\", event: \"undo\"}. The button sends the event to your LiveView.",
          ~S"""
          <.button phx-click="archive" disabled={@archived}>
            {if @archived, do: "Archived", else: "Archive the project"}
          </.button>
          """

  example :kinds,
          "Kinds",
          "An error stays until people close it here, because it has duration: 0.",
          ~S"""
          <.button phx-click="toast" phx-value-kind="info">Info</.button>
          <.button phx-click="toast" phx-value-kind="warning">Warning</.button>
          <.button phx-click="toast" phx-value-kind="error">Error</.button>
          """

  def init(socket), do: assign(socket, archived: false)

  def handle_event("save", _params, socket),
    do: {:noreply, LanternUI.send_toast(socket, :success, "Changes saved.")}

  def handle_event("archive", _params, socket) do
    {:noreply,
     socket
     |> assign(archived: true)
     |> LanternUI.send_toast(:success, "Project archived.",
       action: %{label: "Undo", event: "undo"}
     )}
  end

  def handle_event("undo", _params, socket), do: {:noreply, assign(socket, archived: false)}

  def handle_event("toast", %{"kind" => "info"}, socket),
    do: {:noreply, LanternUI.send_toast(socket, :info, "Tom joined the project.")}

  def handle_event("toast", %{"kind" => "warning"}, socket),
    do: {:noreply, LanternUI.send_toast(socket, :warning, "Storage is almost full.")}

  def handle_event("toast", _params, socket),
    do:
      {:noreply,
       LanternUI.send_toast(socket, :error, "The file is too large.",
         title: "Export failed",
         duration: 0
       )}
end
