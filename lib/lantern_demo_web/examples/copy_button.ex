defmodule LanternDemoWeb.Examples.CopyButton do
  @moduledoc false
  use LanternDemoWeb.Site.Example

  example :icon, "Beside a value", "An icon with a name. It turns into a check mark.", ~S"""
  <p>
    Order ORD-1047 <.copy_button id="copy-order" value="ORD-1047" label="Copy order number" size="sm" />
  </p>
  """

  example :text, "With text", "When copying is the thing to do here.", ~S"""
  <.copy_button id="copy-link" value="https://acme.test/invite/8f2c" variant="outline">
    Copy invite link
  </.copy_button>
  """

  example :command, "A command", "The sign in front is not copied.", ~S"""
  <.copy_field id="install" prompt="$" value="mix deps.get && mix ecto.setup" />
  """

  example :secret,
          "A secret",
          "Hidden until people press the eye, and hidden again after 30 seconds. They can copy it without looking.",
          ~S"""
          <.copy_field id="api-key" label="API key" value="acme_test_7Yc2mQ9vR4sKx1Lz" secret />
          """

  example :once,
          "Shown once",
          "Make the key, show it, and forget it when people are done.",
          ~S"""
          <.button :if={!@new_key} phx-click="create-key">Create a key</.button>
          <div :if={@new_key}>
            <.copy_field id="new-key" label="New key" value={@new_key} secret />
            <p><.button phx-click="forget-key">I saved it</.button></p>
          </div>
          """

  example :ask,
          "A secret that stays on the server",
          "The page does not have it. The eye and the copy button ask for it.",
          ~S"""
          <.copy_field id="db-password" label="Password" on_reveal="reveal" phx-value-id="main" />
          """

  @keyboard [{["Enter"], "Copy, or show and hide the secret."}]
  @accessibility [
    "A screen reader hears “Copied”, or “Could not copy”.",
    "The eye is a toggle button: a screen reader says whether it is pressed."
  ]

  def init(socket), do: assign(socket, new_key: nil)

  def handle_event("reveal", %{"id" => "main"}, socket),
    do: {:reply, %{value: "acme_test_h7Qw2nLx"}, socket}

  def handle_event("create-key", _params, socket),
    do: {:noreply, assign(socket, new_key: "acme_test_" <> Base.url_encode64(:rand.bytes(12)))}

  def handle_event("forget-key", _params, socket), do: {:noreply, assign(socket, new_key: nil)}
end
