defmodule LanternDemoWeb.Examples.Button do
  @moduledoc false
  use LanternDemoWeb.Site.Code, "button"

  def examples do
    [
      actions:
        {"Page actions", "One solid button for the main action. Everything else stays quieter."},
      variants: {"Variants", "Six surfaces, from loudest to quietest."},
      colors: {"Colors", "Color says what the action does, and works with every variant."},
      sizes: {"Sizes", "Pick the size of the controls next to it."},
      icons:
        {"Icons",
         "An icon-only button needs a label. It becomes the accessible name and the tooltip."},
      links: {"Links", "Give it navigate, patch or href and it renders a link."},
      group: {"Group", "Join buttons that act on the same thing."},
      pending:
        {"Pending", "The button locks itself while the server works. This one takes a second."},
      confirm: {"Confirm", "Open an alert dialog before anything that cannot be undone."}
    ]
  end

  def keyboard do
    [
      {["Tab"], "Move to the button."},
      {["Enter"], "Press it, or follow the link."},
      {["Space"], "Press it. A link button ignores Space, like any link."}
    ]
  end

  def accessibility do
    [
      "It renders a real button element, or a real link when it has navigate, patch or href.",
      "Set label on icon-only buttons. A screen reader has nothing else to read.",
      "A disabled link stays visible, leaves the tab order and is announced as disabled.",
      "Color alone does not explain an action. Name the action in the text."
    ]
  end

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

  # Every other button only shows that its click reached the server.
  def handle_event(event, _params, socket),
    do: {:noreply, LanternUI.send_toast(socket, :info, ~s(The server got "#{event}".))}
end
