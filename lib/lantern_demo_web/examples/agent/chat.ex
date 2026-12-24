defmodule LanternDemoWeb.Examples.Agent.Chat do
  @moduledoc false
  use LanternDemoWeb.Site.Example

  @first [%{id: "first", from: "user", text: "Compare mint chip to last summer"}]

  example :chat, "Chat", "Send something and two agents answer.", ~S"""
  <.chat id="chat" label="Flavor assistant" streaming={@chat.streaming}>
    <:tab
      :for={tab <- ["Flavors", "Suppliers"]}
      active={tab == @tab}
      on_click={JS.push("tab", value: %{to: tab})}
    >
      {tab}
    </:tab>
    <:actions>
      <.button size="icon-sm" variant="ghost" aria-label="New chat" phx-click="new">
        <.icon name="plus" />
      </.button>
      <.button size="icon-sm" variant="ghost" aria-label="Earlier chats" phx-click="history">
        <.icon name="clock" />
      </.button>
      <.button size="icon-sm" variant="ghost" aria-label="More" phx-click="more">
        <.icon name="ellipsis-horizontal" />
      </.button>
    </:actions>
    <.chat_message
      :for={message <- @chat.messages}
      id={"chat-" <> message.id}
      from={message.from}
      title={message[:title]}
      detail={message[:detail]}
      time={message[:time]}
      pending={message[:pending] == true}
    >
      {message.text}
    </.chat_message>
    <:composer>
      <.prompt_bar
        id="chat-prompt"
        size="sm"
        placeholder="Prompt or tag a flavor with @"
        on_send="send"
        streaming={@chat.streaming}
        on_stop="stop"
      >
        <:source name="Mint chip" description="Classic" />
        <:source name="Pistachio" description="Nutty" />
        <:source name="Peach" description="Summer only" />
      </.prompt_bar>
    </:composer>
  </.chat>
  """

  script(:chat, answer(@first))

  example :plain, "Only messages", "Without tabs and without a place to write.", ~S"""
  <.chat id="plain" label="Yesterday">
    <.chat_message from="user">Which flavor sells best on Sundays?</.chat_message>
    <.chat_message title="Sales history" detail="Flavor data" time="3s">
      Pistachio, by a small margin over mint chip.
    </.chat_message>
  </.chat>
  """

  example :pending, "While it answers", "A message that is not final yet is soft.", ~S"""
  <.chat id="pending" label="Order" streaming>
    <.chat_message from="user">How much pistachio is left?</.chat_message>
    <.chat_message title="Stock" detail="Freezer 2" pending>Counting the tubs.</.chat_message>
    <:composer>
      <.prompt_bar id="pending-prompt" size="sm" on_send="send" on_stop="stop" streaming />
    </:composer>
  </.chat>
  """

  @keyboard [
    {["Tab"], "Goes through the tabs, the actions, the conversation and the field."},
    {["↓", "↑"], "Scrolls the conversation while it has the focus."}
  ]
  @accessibility [
    "The conversation is a log. Screen readers read an answer when it is complete.",
    "The conversation follows new messages only while the person is at its end."
  ]

  def init(socket), do: assign(socket, tab: "Flavors")

  def handle_event("send", %{"text" => text, "message_id" => id}, socket) do
    messages = Enum.map(socket.assigns.chat.messages, &Map.delete(&1, :pending))
    message = %{id: id, from: "user", text: text}
    {:noreply, play(socket, :chat, answer(messages ++ [message]))}
  end

  def handle_event("stop", _params, socket) do
    messages = Enum.map(socket.assigns.chat.messages, &Map.delete(&1, :pending))
    {:noreply, play(socket, :chat, [{0, messages: messages, streaming: false}, {1, []}])}
  end

  def handle_event("new", _params, socket),
    do: {:noreply, play(socket, :chat, [{0, messages: [], streaming: false}, {1, []}])}

  def handle_event("tab", %{"to" => tab}, socket), do: {:noreply, assign(socket, tab: tab)}

  defp answer(messages) do
    id = List.last(messages).id

    first = %{
      id: id <> "-1",
      from: "agent",
      title: "Sales history",
      detail: "Flavor data",
      time: "4s",
      text: "Pulled 3 summers of mint chip sales for comparison."
    }

    second = %{
      id: id <> "-2",
      from: "agent",
      title: "Comparison",
      detail: "Trend detection",
      time: "2s",
      text: "Mint chip is up 12% with stronger weekend peaks."
    }

    [
      {0, messages: messages, streaming: true},
      {500, messages: messages ++ [first]},
      {1400, messages: messages ++ [first, Map.put(second, :pending, true)]},
      {1200, messages: messages ++ [first, second], streaming: false}
    ]
  end
end
