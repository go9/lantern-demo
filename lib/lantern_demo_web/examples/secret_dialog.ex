defmodule LanternDemoWeb.Examples.SecretDialog do
  @moduledoc false
  use LanternDemoWeb.Site.Example

  example :key,
          "A new key",
          "The server sends the key straight to the browser. When the window closes, the page forgets it.",
          ~S"""
          <.button phx-click="create-key">Create a key</.button>
          <.secret_dialog id="new-key" title="Copy your new key">
            You will not see it again. Keep it where your team keeps its secrets.
          </.secret_dialog>
          """

  example :codes,
          "More lines",
          "Under the secret there is room for what to do with it. The page hears when it closes.",
          ~S"""
          <.button phx-click="create-codes">New recovery codes</.button>
          <.form_status saved={@codes_kept && "You have your codes."} />
          <.secret_dialog id="codes" title="Your recovery codes" on_close="codes-kept">
            Each one works once.
            <:more>
              <.button variant="link" size="sm" href="/components/secret-dialog">How they work</.button>
            </:more>
          </.secret_dialog>
          """

  example :done, "Your own button", "Let the button say what people have to do first.", ~S"""
  <.button phx-click="create-password">Reset the password</.button>
  <.secret_dialog id="password" title="A password for Priya" done="I have sent it to Priya">
    It works one time. Then Priya picks a new one.
  </.secret_dialog>
  """

  example :inline,
          "In the page",
          "For a page that shows the key where it was made, without a window.",
          ~S"""
          <.stack>
            <div><.button phx-click="create-inline-key">Create a key</.button></div>
            <.inline_secret id="page-key" title="Copy your new key.">
              You will not see it again.
            </.inline_secret>
          </.stack>
          """

  @accessibility [
    "Only its own button closes it, so nobody loses the secret with Escape or a click outside.",
    "The secret can have the focus, to scroll it and to select it with the keyboard."
  ]

  def init(socket), do: assign(socket, codes_kept: false)

  def handle_event("codes-kept", _params, socket),
    do: {:noreply, assign(socket, codes_kept: true)}

  def handle_event("create-key", _params, socket),
    do: {:noreply, LanternUI.show_secret(socket, "new-key", "acme_test_" <> code(24))}

  def handle_event("create-inline-key", _params, socket),
    do: {:noreply, LanternUI.show_secret(socket, "page-key", "acme_test_" <> code(24))}

  def handle_event("create-password", _params, socket),
    do: {:noreply, LanternUI.show_secret(socket, "password", code(10))}

  def handle_event("create-codes", _params, socket),
    do:
      {:noreply,
       LanternUI.show_secret(socket, "codes", Enum.map_join(1..8, "\n", fn _ -> code(6) end))}

  defp code(bytes), do: Base.encode32(:rand.bytes(bytes), case: :lower, padding: false)
end
