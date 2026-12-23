defmodule LanternDemoWeb.Examples.Agent.AgentAsk do
  @moduledoc false
  use LanternDemoWeb.Site.Example

  @asks [
    %{
      id: "design",
      icon: "photo",
      title: "Let Scoop Ops read your design files",
      reason:
        "Your team pasted 38 design links in #design this month. Scoop Ops can't open any of them yet.",
      submit: "Connect design files",
      working: "Connecting design files…",
      done: "Design files connected",
      channel: "design",
      detail: "this month",
      rows: ["design/pistachio-tub", "design/summer-menu"],
      summary: "38 links, 6 files"
    },
    %{
      id: "payouts",
      icon: "circle-stack",
      title: "Let Scoop Ops check shop payouts",
      reason:
        "Three scoop shops asked about late payouts in #ops this week. Scoop Ops can't see them yet.",
      submit: "Connect payouts",
      working: "Connecting payouts…",
      done: "Payouts connected",
      channel: "ops",
      detail: "this week",
      rows: ["Mission St: payout still pending?", "Harbor: missing Friday payout"],
      summary: "3 questions"
    },
    %{
      id: "repairs",
      icon: "inbox",
      title: "Let Scoop Ops file freezer repairs",
      reason:
        "Freezer 4 at the Mission St shop was reported warm twice in #shops. Scoop Ops could open the ticket.",
      submit: "Connect tickets",
      working: "Connecting tickets…",
      done: "Tickets connected",
      channel: "shops",
      detail: "today",
      rows: ["Freezer 4 reading −4°F again", "Pistachio tubs going soft"],
      summary: "2 reports"
    }
  ]

  example :stack, "Several questions", "Point at the top edge to see the ones that wait.", ~S"""
  <.agent_asks id="stack" label={if length(@stack.asks) == 1, do: "suggestion", else: "suggestions"}>
    <:ask :for={ask <- @stack.asks} id={ask.id} title={ask.title} icon={ask.icon}>
      <.agent_ask
        id={"ask-#{ask.id}"}
        title={ask.title}
        submit={ask.submit}
        decline="Not now"
        state={@stack.states[ask.id]}
        note={if @stack.states[ask.id] == "done", do: ask.done, else: ask.working}
        on_submit={JS.push("stack", value: %{id: ask.id})}
      >
        {ask.reason}
        <:evidence title={"# #{ask.channel}"} detail={ask.detail}>
          <div :for={row <- ask.rows}><.icon name={ask.icon} /> {row}</div>
        </:evidence>
        <:summary><.icon name={ask.icon} /> {ask.summary}</:summary>
      </.agent_ask>
    </:ask>
    <:empty>
      No more suggestions for now
      <.button size="sm" variant="ghost" phx-click="again">Show them again</.button>
    </:empty>
  </.agent_asks>
  """

  script(:stack, [
    {0, asks: @asks, states: %{}},
    {4500, states: %{"design" => "working"}},
    {1500, states: %{"design" => "done"}},
    {1200, asks: tl(@asks)}
  ])

  example :yes_no, "Yes or no", "Dismiss and Discuss put the question off.", ~S"""
  <.agent_ask
    id="yes-no"
    type="yes_no"
    title="Is Harbor open on Sunday?"
    dismiss="Dismiss"
    discuss="Discuss"
    on_submit="answer"
  >
    The delivery needs someone at the door.
  </.agent_ask>
  """

  example :choice, "One choice", "With the one the agent would take, and room for another.", ~S"""
  <.agent_ask
    id="choice"
    type="choice"
    title="How should the pistachio ship?"
    options={[
      %{label: "Ship tonight", value: "now", description: "Arrives before the weekend"},
      %{label: "Wait for the full case", value: "wait", description: "Saves $40 of freight"}
    ]}
    recommended="wait"
    other="Something else…"
    dismiss="Dismiss"
    on_submit="answer"
  />
  """

  example :choices, "Several choices", "The answer is a list.", ~S"""
  <.agent_ask
    id="choices"
    type="choices"
    title="Which shops get the new flavor?"
    options={["Mission St", "Harbor", "Old Town"]}
    on_submit="answer"
  />
  """

  example :text, "Text", "When the server refuses it, the text stays.", ~S"""
  <.agent_ask
    id="text"
    type="text"
    title="What should the new flavor be called?"
    placeholder="Type an answer"
    error={@error}
    on_submit="name"
  />
  """

  example :secret, "Secret", "It goes to the server once and never comes back.", ~S"""
  <.agent_ask
    id="secret"
    type="secret"
    title="I need the key of the label printer"
    placeholder="PRINTER_KEY"
    state={@secret}
    note="PRINTER_KEY is set"
    submit="Save"
    on_submit="secret"
  >
    Scoop Ops is only told that it is set.
  </.agent_ask>
  """

  example :file, "File", "An upload of your LiveView.", ~S"""
  <.agent_ask
    id="file"
    type="file"
    title="Send me the summer menu"
    upload={@uploads.menu}
    phx-change="validate"
    on_submit="file"
  >
    A PDF or a picture of it.
  </.agent_ask>
  """

  @keyboard [
    {["Tab"], "Goes through the question in front, then to the ones behind it."},
    {["Enter"], "On a question behind brings it to the front. In a field it sends the answer."},
    {["Escape"], "Folds the questions into the small button."}
  ]
  @accessibility [
    "Only the question in front can be reached and read. The others are one button each.",
    "Screen readers hear what goes on after an answer, and an error as soon as it is there.",
    "When a question is gone and the focus was on it, the focus moves to the next one, or to the element that focus_next names."
  ]

  def init(socket) do
    socket
    |> assign(error: nil, secret: "waiting")
    |> Phoenix.LiveView.allow_upload(:menu, accept: ~w(.pdf .png .jpg), max_file_size: 5_000_000)
  end

  def handle_event("stack", %{"id" => id, "answer" => "approve"}, socket) do
    asks = Enum.reject(socket.assigns.stack.asks, &(&1.id == id))

    {:noreply,
     play(socket, :stack, [
       {0, states: %{id => "working"}},
       {1500, states: %{id => "done"}},
       {1200, asks: asks}
     ])}
  end

  def handle_event("stack", %{"id" => id}, socket) do
    asks = Enum.reject(socket.assigns.stack.asks, &(&1.id == id))
    {:noreply, play(socket, :stack, [{0, asks: asks}])}
  end

  def handle_event("again", _params, socket),
    do: {:noreply, play(socket, :stack, [{0, asks: @asks, states: %{}}])}

  def handle_event("name", %{"answer" => name}, socket) do
    error = if String.length(name) < 4, do: "Use at least 4 letters."
    socket = if error, do: socket, else: LanternUI.send_toast(socket, :success, "Saved #{name}.")
    {:noreply, assign(socket, error: error)}
  end

  # A real app keeps the secret here. This one drops it.
  def handle_event("secret", _params, socket), do: {:noreply, assign(socket, secret: "done")}
  def handle_event("validate", _params, socket), do: {:noreply, socket}

  def handle_event("file", _params, socket) do
    names =
      Phoenix.LiveView.consume_uploaded_entries(socket, :menu, fn _, entry ->
        {:ok, entry.client_name}
      end)

    {:noreply, LanternUI.send_toast(socket, :success, "Got #{Enum.join(names, ", ")}.")}
  end

  def handle_event("answer", params, socket) do
    params = params |> Map.take(~w(answer answer_other action)) |> inspect()
    {:noreply, LanternUI.send_toast(socket, :info, "The server got #{params}")}
  end
end
