defmodule LanternDemoWeb.Examples.Button do
  @moduledoc false
  use LanternDemoWeb.Site.Example, stage: "row"

  example :actions,
          "Page actions",
          "One solid button for the main action. The rest is quieter.",
          ~S"""
          <.button variant="ghost" phx-click="discard">Discard</.button>
          <.button phx-click="save-draft">Save draft</.button>
          <.button variant="solid" phx-click="publish">Publish</.button>
          """

  example :form, "In a form", "It submits, and locks itself while the server works.", ~S"""
  <form id="save-form" phx-submit="save">
    <.button variant="solid" phx-disable-with="Saving…">Save changes</.button>
  </form>
  """

  example :saved,
          "A Save that answers",
          "It says “Saved” itself, for two seconds. Take the name out, and the field says why it was not saved.",
          ~S"""
          <form id="name-form" phx-submit="rename">
            <.stack>
              <.input id="name" name="name" label="Name" value={@name} errors={@name_errors} />
              <.form_actions>
                <.button variant="solid" saved={@name_saved?}>Save</.button>
              </.form_actions>
            </.stack>
          </form>
          """

  example :links,
          "Links",
          "With navigate, patch or href it is a link that looks like a button.",
          ~S"""
          <.button navigate="/components">All components</.button>
          <.button href="https://hexdocs.pm/lantern_ui">HexDocs</.button>
          <.button navigate="/components" disabled>Not available</.button>
          """

  example :icons,
          "Icons",
          "An icon alone needs a label: its accessible name and its tooltip.",
          ~S"""
          <.button phx-click="new-ticket"><.icon name="plus" /> New ticket</.button>
          <.button size="icon" label="Filter" kbd="F" phx-click="filter">
            <.icon name="funnel" />
          </.button>
          <.button size="icon" variant="ghost" color="danger" label="Delete" phx-click="delete">
            <.icon name="trash" />
          </.button>
          """

  example :count,
          "A count",
          "For what is new: at the corner of an icon, or after the text. At 0 it goes away.",
          ~S"""
          <.button size="icon" variant="ghost" label="Messages" count={@unread} phx-click="read">
            <.icon name="inbox" />
          </.button>
          <.button count={120} phx-click="read">Reviews</.button>
          """

  example :colors,
          "Colors",
          "Color says what the action means. The text has to say it too.",
          ~S"""
          <.button variant="solid" color="danger" phx-click="delete-account">Delete account</.button>
          <.button variant="solid" color="success" phx-click="approve">Approve</.button>
          <.button variant="solid" color="warning" phx-click="pause">Pause billing</.button>
          <.button variant="solid" color="info" phx-click="explain">Learn more</.button>
          <.button color="danger" phx-click="remove">Remove</.button>
          """

  example :variants, "Variants", "Every variant takes every color.", ~S"""
  <.button variant="solid" phx-click="solid">Solid</.button>
  <.button variant="soft" phx-click="soft">Soft</.button>
  <.button variant="surface" phx-click="surface">Surface</.button>
  <.button variant="outline" phx-click="outline">Outline</.button>
  <.button variant="dashed" phx-click="dashed">Dashed</.button>
  <.button variant="ghost" phx-click="ghost">Ghost</.button>
  """

  example :sizes,
          "Sizes",
          "24 to 40 pixels high, like the inputs. Use the size of what is next to it.",
          ~S"""
          <.button size="xs" phx-click="xs">Extra small</.button>
          <.button size="sm" phx-click="sm">Small</.button>
          <.button phx-click="md">Medium</.button>
          <.button size="lg" phx-click="lg">Large</.button>
          <.button size="xl" phx-click="xl">Extra large</.button>
          """

  example :toggle, "Toggle", "Pressed says whether it is on. The server keeps the state.", ~S"""
  <.button pressed={@watching} phx-click="watch">Watch</.button>
  <.button size="icon" variant="ghost" label="Bookmark" pressed={@saved} phx-click="bookmark">
    <.icon name="bookmark" />
  </.button>
  """

  example :reason,
          "Off, with a reason",
          "The reason shows on hover and on focus. Without one, the button leaves the tab order.",
          ~S"""
          <.button disabled disabled_reason="Only owners can publish." phx-click="publish">Publish</.button>
          <.button
            size="icon"
            label="Delete"
            disabled
            disabled_reason="It still has 3 open orders."
            phx-click="delete"
          >
            <.icon name="trash" />
          </.button>
          <.button phx-click="archive" disabled>Archive</.button>
          """

  example :group,
          "Group",
          "Join buttons that belong together. A dropdown makes a split button.",
          ~S"""
          <.button_group aria-label="History">
            <.button phx-click="undo">Undo</.button>
            <.button phx-click="redo">Redo</.button>
          </.button_group>

          <.button_group aria-label="Merge">
            <.button variant="solid" phx-click="merge">Merge</.button>
            <.dropdown id="merge-options" placement="bottom-end">
              <:toggle>
                <.button variant="solid" size="icon" label="Other ways to merge">
                  <.icon name="chevron-down" />
                </.button>
              </:toggle>
              <.dropdown_button phx-click="squash">Squash and merge</.dropdown_button>
              <.dropdown_button phx-click="rebase">Rebase and merge</.dropdown_button>
            </.dropdown>
          </.button_group>
          """

  example :long, "Long text", "Text in a span ends in … when there is no room for it.", ~S"""
  <div style="width: 220px">
    <.button phx-click="open">
      <.icon name="document" /> <span>Annual report for the board, final version.pdf</span>
    </.button>
  </div>
  """

  @keyboard [
    {["Tab"], "Move to the button."},
    {["Enter"], "Press it, or follow the link."},
    {["Space"], "Press it. A link ignores Space, like any link."}
  ]

  @accessibility [
    "It is a real button, or a real link when it has navigate, patch or href.",
    "A disabled link has no target, is not a tab stop and is announced as disabled.",
    "Name a group with aria-label.",
    "With saved, a screen reader hears “Saved” once, and the button keeps the focus."
  ]

  def init(socket),
    do:
      assign(socket,
        watching: true,
        saved: false,
        unread: 3,
        name: "Priya Shah",
        name_errors: [],
        name_saved?: false
      )

  def handle_event("save", _params, socket) do
    Process.sleep(1000)
    {:noreply, LanternUI.send_toast(socket, :success, "Changes saved.")}
  end

  def handle_event("rename", %{"name" => name}, socket) do
    Process.sleep(600)

    if String.trim(name) == "",
      do:
        {:noreply, assign(socket, name: name, name_errors: ["write a name"], name_saved?: false)},
      else: {:noreply, assign(socket, name: name, name_errors: [], name_saved?: true)}
  end

  def handle_event("read", _params, socket),
    do: {:noreply, assign(socket, unread: max(socket.assigns.unread - 1, 0))}

  def handle_event("watch", _params, socket), do: {:noreply, update(socket, :watching, &(!&1))}
  def handle_event("bookmark", _params, socket), do: {:noreply, update(socket, :saved, &(!&1))}
end
