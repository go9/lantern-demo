defmodule LanternDemoWeb.Examples.Button do
  @moduledoc false
  use LanternDemoWeb.Site.Example, stage: "row"

  example :actions,
          "Page actions",
          "One solid button for the main action. Everything else stays quieter.",
          ~S"""
            <.button variant="ghost" phx-click="discard">Discard</.button>
            <.button phx-click="save-draft">Save draft</.button>
            <.button variant="solid" phx-click="publish">Publish</.button>
          """

  example :variants, "Variants", "Six surfaces, from loudest to quietest.", ~S"""
  <.button variant="solid" phx-click="solid">Solid</.button>
  <.button variant="soft" phx-click="soft">Soft</.button>
  <.button variant="surface" phx-click="surface">Surface</.button>
  <.button variant="outline" phx-click="outline">Outline</.button>
  <.button variant="dashed" phx-click="dashed">Dashed</.button>
  <.button variant="ghost" phx-click="ghost">Ghost</.button>
  """

  example :colors,
          "Colors",
          "Color says what the action does, and works with every variant.",
          ~S"""
            <.button variant="solid" color="primary" phx-click="send-invoice">Send invoice</.button>
            <.button variant="solid" color="danger" phx-click="delete-account">Delete account</.button>
            <.button variant="soft" color="success" phx-click="approve">Approve</.button>
            <.button variant="soft" color="warning" phx-click="pause-billing">Pause billing</.button>
            <.button variant="soft" color="danger" phx-click="remove">Remove</.button>
          """

  example :sizes, "Sizes", "Pick the size of the controls next to it.", ~S"""
  <.button size="xs" phx-click="extra-small">Extra small</.button>
  <.button size="sm" phx-click="small">Small</.button>
  <.button size="md" phx-click="medium">Medium</.button>
  <.button size="lg" phx-click="large">Large</.button>
  <.button size="xl" phx-click="extra-large">Extra large</.button>
  """

  example :icons,
          "Icons",
          "An icon-only button needs a label. It becomes the accessible name and the tooltip.",
          ~S"""
            <.button phx-click="new-ticket"><.icon name="plus" /> New ticket</.button>
            <.button phx-click="next">Next <.icon name="arrow-right" /></.button>
            <.button size="icon" label="Filter" kbd="F" phx-click="filter">
              <.icon name="funnel" />
            </.button>
            <.button size="icon" label="Delete" color="danger" variant="ghost" phx-click="delete-ticket">
              <.icon name="trash" />
            </.button>
          """

  example :links, "Links", "Give it navigate, patch or href and it renders a link.", ~S"""
  <.button navigate="/components">All components</.button>
  <.button href="https://hexdocs.pm/lantern_ui">HexDocs</.button>
  <.button navigate="/components" disabled>Not available</.button>
  """

  example :group, "Group", "Join buttons that act on the same thing.", ~S"""
  <.button_group aria-label="History">
    <.button phx-click="undo">Undo</.button>
    <.button phx-click="redo">Redo</.button>
  </.button_group>
  """

  example :pending,
          "Pending",
          "The button locks itself while the server works. This one takes a second.",
          ~S"""
            <form id="pending-form" phx-submit="save">
              <.button type="submit" variant="solid" phx-disable-with="Saving…">
                Save changes
              </.button>
            </form>
          """

  example :confirm,
          "Confirm",
          "Open an alert dialog before anything that cannot be undone.",
          ~S"""
            <.button color="danger" phx-click={LanternUI.open_dialog("delete-draft")}>
              Delete draft
            </.button>

            <.alert_dialog id="delete-draft">
              <:title>Delete this draft?</:title>
              <:description>The draft and its comments are removed for everyone.</:description>
              <:cancel>
                <.button phx-click={LanternUI.close_dialog("delete-draft")}>Keep it</.button>
              </:cancel>
              <:action>
                <.button variant="solid" color="danger" phx-click="delete">Delete draft</.button>
              </:action>
            </.alert_dialog>
          """

  @keyboard [
    {["Tab"], "Move to the button."},
    {["Enter"], "Press it, or follow the link."},
    {["Space"], "Press it. A link button ignores Space, like any link."}
  ]

  @accessibility [
    "It renders a real button element, or a real link when it has navigate, patch or href.",
    "Set label on icon-only buttons. A screen reader has nothing else to read.",
    "A disabled link stays visible, leaves the tab order and is announced as disabled.",
    "Color alone does not explain an action. Name the action in the text."
  ]

  def handle_event("save", _params, socket) do
    Process.sleep(1000)
    {:noreply, LanternUI.send_toast(socket, :success, "Changes saved.")}
  end

  def handle_event("delete", _params, socket) do
    {:noreply,
     socket
     |> LanternUI.close_dialog("delete-draft")
     |> LanternUI.send_toast(:success, "Draft deleted.")}
  end
end
