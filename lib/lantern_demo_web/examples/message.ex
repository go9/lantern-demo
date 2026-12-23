defmodule LanternDemoWeb.Examples.Message do
  @moduledoc false
  use LanternDemoWeb.Site.Example

  example :chat, "Two people", "Yours sit on the right in the primary color.", ~S"""
  <.stack gap="sm">
    <.message>
      <:avatar><.avatar initials="PS" size="sm" /></:avatar>
      <:header>Priya, Support</:header>
      The export works again. Can you check?
      <:footer>17:52</:footer>
    </.message>
    <.message align="end" color="primary">
      <:header>You</:header>
      Just tried it, all good. Thanks!
      <:footer>17:53</:footer>
    </.message>
  </.stack>
  """

  example :quote, "Replying to something", "Quote what is being answered above the reply.", ~S"""
  <.message align="end" color="primary">
    <:header>You</:header>
    <:quote>The export stops at 500 rows.</:quote>
    Fixed in version 2.4. It is described at <a href="#">the release notes</a>.
  </.message>
  """

  example :content, "More than text", "A message can hold other components.", ~S"""
  <.message>
    <:avatar><.avatar initials="TB" size="sm" /></:avatar>
    <:header>Tom</:header>
    <.stack gap="sm">
      <span>Shall I release version 2.4 now?</span>
      <span :if={@answer}>You said: {@answer}</span>
      <div :if={!@answer} style="display: flex; flex-wrap: wrap; align-items: center; gap: 10px">
        <.button size="sm" variant="solid" phx-click="answer" phx-value-with="yes">Yes</.button>
        <.button size="sm" phx-click="answer" phx-value-with="not today">Not today</.button>
      </div>
    </.stack>
  </.message>
  """

  example :plain, "Without extras", "Leave the name out when it is clear who is talking.", ~S"""
  <.stack gap="sm">
    <.message>Is anyone there?</.message>
    <.message align="end" color="primary">Yes, how can I help?</.message>
  </.stack>
  """

  def init(socket), do: assign(socket, answer: nil)

  def handle_event("answer", %{"with" => answer}, socket),
    do: {:noreply, assign(socket, answer: answer)}
end
