defmodule LanternDemoWeb.Examples.MessageScroller do
  @moduledoc false
  use LanternDemoWeb.Site.Example

  example :chat,
          "A conversation",
          "It follows new messages. Scroll up and it stays there until you jump back.",
          ~S"""
          <.message_scroller id="support" label="Support" style="height: 220px">
            <.message_scroller_item :for={{text, i} <- Enum.with_index(@messages)} id={"support-#{i}"}>
              <.message
                align={if rem(i, 2) == 0, do: "start", else: "end"}
                color={if rem(i, 2) == 0, do: "neutral", else: "primary"}
              >
                {text}
              </.message>
            </.message_scroller_item>
          </.message_scroller>
          <p>
            <.button size="sm" phx-click="write" disabled={length(@messages) == 12}>Add a message</.button>
          </p>
          """

  example :earlier,
          "Earlier messages",
          "Load them and you stay where you were. A line shows where the new ones start.",
          ~S"""
          <.message_scroller
            id="history"
            label="History"
            on_earlier={@from > 1 && "earlier"}
            style="height: 220px"
          >
            <%= for i <- @from..40 do %>
              <.message_scroller_item :if={i == 38} id="unread"><.separator text="New" /></.message_scroller_item>
              <.message_scroller_item id={"history-#{i}"}>
                <.message>Message {i}</.message>
              </.message_scroller_item>
            <% end %>
          </.message_scroller>
          """

  example :top, "Start at the top", "For a transcript that people read from the start.", ~S"""
  <.message_scroller id="transcript" label="Transcript" follow={false} style="height: 160px">
    <.message_scroller_item :for={i <- 1..6} id={"transcript-#{i}"}>
      <.message>Line {i} of the call</.message>
    </.message_scroller_item>
  </.message_scroller>
  """

  example :busy,
          "While an answer comes in",
          "Busy tells screen readers to wait until the answer is complete.",
          ~S"""
          <.message_scroller id="answer" label="Answer" busy style="height: 110px">
            <.message_scroller_item id="answer-1">
              <.message>Looking at your last 12 orders <.loading variant="dots" size="sm" /></.message>
            </.message_scroller_item>
          </.message_scroller>
          """

  @texts [
    "Hello, how can I help?",
    "The export stops at 500 rows.",
    "I see it. Which browser do you use?",
    "Firefox on a Mac.",
    "Thanks. We are looking at it.",
    "Great.",
    "It is fixed. Can you try again?",
    "Works. All 1,284 rows."
  ]

  def init(socket), do: assign(socket, messages: Enum.take(@texts, 5), from: 31)

  def handle_event("earlier", _params, socket), do: {:noreply, update(socket, :from, &(&1 - 10))}

  def handle_event("write", _params, socket) do
    {:noreply,
     update(socket, :messages, fn messages ->
       messages ++ [Enum.at(@texts, rem(length(messages), length(@texts)))]
     end)}
  end
end
