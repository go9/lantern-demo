defmodule LanternDemoWeb.Examples.DiffViewer do
  @moduledoc false
  use LanternDemoWeb.Site.Example

  @old """
  name: web
  region: frankfurt
  machines: 2
  memory: 512
  port: 4000
  health: /health
  timeout: 30
  retries: 3
  logs: json
  """
  @new @old
       |> String.replace("machines: 2", "machines: 3")
       |> String.replace("logs: json", "logs: json\nalerts: on")

  @patch """
  @@ -2,4 +2,4 @@ name: web
   region: frankfurt
  -machines: 2
  +machines: 3
   memory: 512
   port: 4000
  @@ -9 +9,2 @@ retries: 3
   logs: json
  +alerts: on
  """

  example :unified,
          "One column",
          "Pass both texts. A long part without a change is folded until you open it.",
          ~S"""
          <.stack>
            <.diff_viewer
              id="config-diff"
              old={@old}
              new={@new}
              context={1}
              old_label="Live"
              new_label="Draft"
            />
            <div>
              <.button :if={@old != @new} size="sm" phx-click="restore">Restore live</.button>
              <.button :if={@old != @new} size="sm" variant="solid" phx-click="apply">Apply the draft</.button>
              <.button :if={@old == @new} size="sm" phx-click="again">Start again</.button>
            </div>
          </.stack>
          """

  example :split, "Side by side", "For wide pages. Long lines wrap.", ~S"""
  <.diff_viewer
    id="config-split"
    mode="split"
    old={@live}
    new={@draft}
    old_label="Before"
    new_label="After"
  />
  """

  example :patch,
          "From a patch",
          "The changes of a file as Git writes them, with its name.",
          ~S"""
          <.diff_viewer id="config-patch" filename="config/web.yaml" patch={@patch} style="max-height: 12rem" />
          """

  example :same, "Nothing changed", "Equal texts say so.", ~S"""
  <.diff_viewer id="config-same" old={@live} new={@live} />
  """

  def init(socket),
    do: assign(socket, old: @old, new: @new, live: @old, draft: @new, patch: @patch)

  def handle_event("restore", _params, socket),
    do: {:noreply, assign(socket, new: socket.assigns.old)}

  def handle_event("apply", _params, socket),
    do: {:noreply, assign(socket, old: socket.assigns.new)}

  def handle_event("again", _params, socket), do: {:noreply, assign(socket, old: @old, new: @new)}
end
