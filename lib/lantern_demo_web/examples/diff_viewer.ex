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

  example :same, "Nothing changed", "Equal texts say so.", ~S"""
  <.diff_viewer id="config-same" old={@live} new={@live} />
  """

  def init(socket), do: assign(socket, old: @old, new: @new, live: @old, draft: @new)

  def handle_event("restore", _params, socket),
    do: {:noreply, assign(socket, new: socket.assigns.old)}

  def handle_event("apply", _params, socket),
    do: {:noreply, assign(socket, old: socket.assigns.new)}

  def handle_event("again", _params, socket), do: {:noreply, init(socket)}
end
