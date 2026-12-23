defmodule LanternDemoWeb.Examples.Shortcut do
  @moduledoc false
  use LanternDemoWeb.Site.Example

  example :press,
          "Press a button",
          "Press C anywhere on this page. In the field it stays a letter.",
          ~S"""
          <.button id="new-task" phx-click="create-task">
            New task <.kbd keys="C" size="xs" />
          </.button>
          <.shortcut key="c" phx-click={JS.dispatch("click", to: "#new-task")} />
          <.input name="note" value="" label="Note" />
          <p>{@tasks} tasks made</p>
          """

  example :server,
          "Without a button",
          "It takes `phx-click` and `phx-value-*`, as a button does.",
          ~S"""
          <.shortcut key="[" phx-click="go-to-week" phx-value-step="-1" />
          <.shortcut key="]" phx-click="go-to-week" phx-value-step="1" />
          <p>Week {@week}. Press <.kbd keys="[" size="xs" /> and <.kbd keys="]" size="xs" /> to change it.</p>
          """

  example :list,
          "Through a list",
          "Press J and K anywhere on this page, then Enter to open the row.",
          ~S"""
          <nav data-lantern-list-nav="page" aria-label="Tickets">
            <.list_row
              :for={{id, title} <- [{"T-12", "Label printer is offline"}, {"T-13", "Refund twice"}, {"T-14", "New address"}]}
              identifier={id}
              title={title}
              href={"##{id}"}
              data-lantern-list-item
            />
          </nav>
          """

  @accessibility [
    "People who speak to their computer can press keys by accident. Let them turn shortcuts off: <.shortcut :if={@shortcuts} … />.",
    "Show the key next to what it does. Nobody finds a hidden key."
  ]

  def init(socket), do: assign(socket, tasks: 0, week: 51)

  def handle_event("create-task", _params, socket),
    do: {:noreply, update(socket, :tasks, &(&1 + 1))}

  def handle_event("go-to-week", %{"step" => step}, socket),
    do: {:noreply, update(socket, :week, &(&1 + String.to_integer(step)))}
end
