defmodule LanternDemoWeb.Examples.Agent.CredentialSetup do
  @moduledoc false
  use LanternDemoWeb.Site.Example

  example :chat, "Two keys", "Paste either key into either field. It moves to its own.", ~S"""
  <.credential_setup
    id="chat"
    title={if @chat.state == "connected", do: "Chat connected", else: "Connect chat"}
    state={@chat.state}
    note="Checking the keys…"
    on_submit="connect"
  >
    <:icon><.icon name="inbox" /></:icon>
    <:link href="https://example.com/apps">Open chat</:link>
    <:field
      name="bot_token"
      label="Bot token"
      description="OAuth & Permissions"
      prefix="xoxb-"
      error={@chat.errors[:token]}
      ending={@chat.endings[:token]}
    />
    <:field
      name="signing_secret"
      label="Signing secret"
      description="Basic Information"
      pattern="[a-fA-F0-9]{32}"
      placeholder="32 characters"
      error={@chat.errors[:secret]}
      ending={@chat.endings[:secret]}
    />
  </.credential_setup>
  """

  script(:chat, [{0, state: "editing", errors: %{}, endings: %{}}])

  example :connected, "Connected", "Only the last characters are left on the page.", ~S"""
  <.credential_setup id="connected" title="Chat connected" state="connected" on_submit="other">
    <:field name="bot_token" label="Bot token" prefix="xoxb-" ending="3f9a" />
    <:field name="signing_secret" label="Signing secret" ending="c21e" />
  </.credential_setup>
  """

  example :errors,
          "Errors",
          "Say what to copy instead. The note goes when the person types.",
          ~S"""
          <.credential_setup id="errors" title="Connect chat" on_submit="other">
            <:field
              name="bot_token"
              label="Bot token"
              description="OAuth & Permissions"
              prefix="xoxb-"
              error="That's a user token. Copy the bot token, which starts with xoxb-."
            />
          </.credential_setup>
          """

  @accessibility [
    "After a refusal the focus is on the first field with an error, and its note is read.",
    "When a key moves to its own field, the focus goes along.",
    "The title and what goes on are read aloud when they change."
  ]

  def handle_event("connect", %{"action" => "replace"}, socket),
    do: {:noreply, play(socket, :chat, [{0, state: "editing", errors: %{}}])}

  def handle_event("connect", %{"action" => "cancel"}, socket),
    do: {:noreply, play(socket, :chat, [{0, state: "connected", errors: %{}}])}

  # A real app tries the keys here and keeps them. This one keeps their last characters.
  def handle_event("connect", %{"bot_token" => token, "signing_secret" => secret}, socket) do
    [token, secret] = Enum.map([token, secret], &String.trim/1)

    errors =
      for {key, error} <- [token: token_error(token), secret: secret_error(secret)],
          error,
          into: %{},
          do: {key, error}

    if errors == %{} do
      endings = %{token: String.slice(token, -4..-1//1), secret: String.slice(secret, -4..-1//1)}

      {:noreply,
       play(socket, :chat, [
         {0, state: "checking", errors: %{}},
         {1600, state: "connected", endings: endings}
       ])}
    else
      {:noreply, play(socket, :chat, [{0, errors: errors}])}
    end
  end

  def handle_event("other", _params, socket),
    do: {:noreply, LanternUI.send_toast(socket, :info, "The server got it.")}

  defp token_error(""), do: "Paste the bot token from OAuth & Permissions."

  defp token_error("xoxp-" <> _),
    do: "That's a user token. Copy the bot token, which starts with xoxb-."

  defp token_error("xoxb-" <> _ = token) when byte_size(token) >= 24, do: nil
  defp token_error("xoxb-" <> _), do: "This token looks cut off. Copy the whole value."

  defp token_error(_),
    do: "Bot tokens start with xoxb-. Copy it again from OAuth & Permissions."

  defp secret_error(""), do: "Paste the signing secret from Basic Information."

  defp secret_error(secret) do
    cond do
      not (secret =~ ~r/^[a-f0-9]+$/i) ->
        "Signing secrets only use a–f and numbers. Copy it again from Basic Information."

      String.length(secret) != 32 ->
        "Signing secrets are 32 characters; this has #{String.length(secret)}. Copy the whole value."

      true ->
        nil
    end
  end
end
