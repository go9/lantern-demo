defmodule LanternDemoWeb.ChatLive do
  @moduledoc "A conversation with an agent. `ShopAssistant` plays the model: put yours in its place."
  use Phoenix.LiveView
  use LanternUI
  use LanternUI.Agent

  alias LanternDemoWeb.ShopAssistant
  alias Phoenix.LiveView.JS

  defguardp is_busy(answer) when answer.state in [:working, :waiting]
  @empty %{text: "", steps: [], tools: [], charts: [], ask: nil, sources: [], follow_ups: []}

  def mount(_params, _session, socket) do
    # Your app loads its messages here, and saves them in `handle_async/3`. This one keeps none.
    lost? = (get_connect_params(socket)["_mounts"] || 0) > 0
    {:ok, start(socket, ShopAssistant.hello(lost?))}
  end

  def render(assigns) do
    ~H"""
    <.chat id="chat" label="Shop assistant" streaming={@answer.state == :working} class="shop-chat">
      <:actions>
        <.button size="icon-sm" variant="ghost" aria-label="Start again" phx-click="restart">
          <.icon name="arrow-path" />
        </.button>
      </:actions>
      <div id="messages" phx-update="stream">
        <.turn :for={{id, message} <- @streams.messages} id={id} message={message} />
      </div>
      <:composer>
        <.prompt_bar id="prompt" size="sm" on_send="ask" on_stop="stop" streaming={is_busy(@answer)} />
      </:composer>
    </.chat>
    """
  end

  defp turn(%{message: %{state: :sent}} = assigns) do
    ~H"""
    <.chat_message id={@id} from="user">{@message.text}</.chat_message>
    """
  end

  defp turn(assigns) do
    %{state: state, steps: steps, text: text} = assigns.message
    working? = state == :working
    thinking? = steps != [] or (working? and text == "")
    assigns = assign(assigns, working?: working?, thinking?: thinking?)

    ~H"""
    <.chat_message id={@id}>
      <.thinking :if={@thinking?} id={"#{@id}-steps"} state={if !@working?, do: "done"}>
        <:step :for={step <- @message.steps}>{step}</:step>
      </.thinking>
      <.tool_chips :if={@message.tools != []} id={"#{@id}-tools"} label="Tools" open={@working?}>
        <:tool :for={t <- @message.tools} label={t.label} target={t.target} output={t.output} />
      </.tool_chips>
      <.insight_chart :for={c <- @message.charts} id={"#{@id}-chart"} label={c.label} labels={c.labels}>
        <:series name={c.label} values={c.values} />
      </.insight_chart>
      <.streaming_text :if={@message.text != ""} id={"#{@id}-text"} streaming={@working?}>
        {markdown(@message.text)}
        <:source :for={source <- @message.sources} title={source} />
        <:follow_up :for={q <- @message.follow_ups} on_click={JS.push("ask", value: %{text: q})}>
          {q}
        </:follow_up>
      </.streaming_text>
      <.agent_ask :if={@message.ask} id={"#{@id}-ask"} on_submit="decide" {@message.ask} />
      <p :if={@message.state == :stopped}>Stopped.</p>
      <p :if={@message.state == :failed}>Something went wrong. Ask again.</p>
    </.chat_message>
    """
  end

  def handle_event(event, params, socket),
    do: {:noreply, event(event, params, socket.assigns.answer, socket)}

  defp event("restart", _params, _answer, socket), do: start(socket, ShopAssistant.hello(false))

  defp event("stop", _params, answer, socket) when is_busy(answer),
    do: socket |> cancel_async(:agent) |> show(%{answer | state: :stopped, ask: nil})

  defp event("decide", params, %{state: :waiting} = answer, socket) do
    {decision, ask} = ShopAssistant.decide(answer.ask, params)
    socket = show(socket, %{answer | ask: ask, state: if(decision, do: :done, else: :waiting)})
    if decision, do: run(socket, &ShopAssistant.go_on(decision, &1)), else: socket
  end

  defp event("ask", %{"text" => text}, answer, socket) when not is_busy(answer) do
    socket
    |> show(%{answer | follow_ups: []})
    |> stream_insert(:messages, new(state: :sent, text: text))
    |> run(&ShopAssistant.answer(text, &1))
  end

  # A click that came too late, for instance on Stop when the answer was just done.
  defp event(_event, _params, _answer, socket), do: socket

  # A model sends a few letters at a time. The page gets them together, ten times a second.
  def handle_info({id, kind, item}, %{assigns: %{answer: %{id: id, state: :working}}} = socket) do
    if !socket.assigns.show_soon?, do: Process.send_after(self(), :show, 100)
    {:noreply, socket |> assign(show_soon?: true) |> update(:answer, &add(&1, kind, item))}
  end

  def handle_info(:show, socket),
    do: {:noreply, socket |> assign(show_soon?: false) |> show(socket.assigns.answer)}

  # The rest of an answer that was stopped.
  def handle_info({_id, _kind, _item}, socket), do: {:noreply, socket}

  def handle_async(:agent, result, %{assigns: %{answer: %{state: :working} = answer}} = socket) do
    case result do
      {:ok, :done} -> {:noreply, show(socket, %{answer | state: :done})}
      {:ok, {:ask, ask}} -> {:noreply, show(socket, %{answer | state: :waiting, ask: ask})}
      {:exit, _reason} -> {:noreply, show(socket, %{answer | state: :failed})}
    end
  end

  def handle_async(:agent, _stopped, socket), do: {:noreply, socket}

  defp start(socket, hello) do
    socket
    |> cancel_async(:agent)
    |> assign(show_soon?: false)
    |> stream(:messages, [], reset: true)
    |> show(new([state: :done] ++ hello))
  end

  # The task belongs to this LiveView: it ends when the person leaves the page.
  defp run(socket, work) do
    answer = new(state: :working)
    page = self()
    emit = fn kind, item -> send(page, {answer.id, kind, item}) end
    socket |> show(answer) |> start_async(:agent, fn -> work.(emit) end)
  end

  defp new(fields),
    do: @empty |> Map.merge(Map.new(fields)) |> Map.put(:id, System.unique_integer([:positive]))

  defp add(answer, :text, text), do: %{answer | text: answer.text <> text}
  defp add(answer, kind, item), do: Map.update!(answer, kind, &(&1 ++ [item]))

  defp show(socket, answer),
    do: socket |> assign(answer: answer) |> stream_insert(:messages, answer)

  defp markdown(text) do
    safe = Keyword.put(MDEx.Document.default_sanitize_options(), :rm_tags, ["img"])
    {:safe, MDEx.to_html!(text, auto_close: true, extension: [table: true], sanitize: safe)}
  end
end
