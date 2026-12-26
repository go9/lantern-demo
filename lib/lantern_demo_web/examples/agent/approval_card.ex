defmodule LanternDemoWeb.Examples.Agent.ApprovalCard do
  @moduledoc false
  use LanternDemoWeb.Site.Example

  @runs [
    %{id: "restock", question: "Send the restock order for $486?"},
    %{id: "menu", question: "Publish the summer menu?"},
    %{id: "refund", question: "Refund Harbor for the melted tubs?"}
  ]

  example :launch, "Questions", "One at a time. The answers go off together with Send.", ~S"""
  <.approval_card
    id="launch"
    label="Before the launch"
    on_submit="answer"
    on_dismiss="dismiss"
    done={@launch.done}
    undo="Undo"
    style="max-width: 20rem"
  >
    <:page id="flavors" title="How many flavors should we launch?">
      <.choices
        name="flavors"
        options={["Three (core line)", "Five (full case)", "Just one hero"]}
        other="Something else…"
      />
    </:page>
    <:page id="mix-ins" title="Which mix-ins should we stock?">
      <.choices
        name="mix_ins"
        options={["Chocolate chips", "Waffle bits", "Sprinkles"]}
        multiple
        other="Something else…"
      />
    </:page>
    <:page id="market" title="Which market do we enter first?">
      <.choices
        name="market"
        options={["Food trucks", "Grocery freezers", "Scoop shops"]}
        other="Something else…"
      />
    </:page>
  </.approval_card>
  """

  script(:launch, [{0, done: nil}])

  example :controls, "Any control", "What was typed stays when you look at another page.", ~S"""
  <.approval_card id="controls" label="Delivery" on_submit="answer" submit_label="Book it" style="max-width: 20rem">
    <:page id="date" title="When should the truck come?">
      <.input type="date" name="date" aria-label="Date" />
    </:page>
    <:page id="note" title="Anything the driver should know?">
      <.textarea name="note" rows={3} aria-label="Note for the driver" />
    </:page>
  </.approval_card>
  """

  example :live,
          "A list that changes",
          "The page you are on stays while questions come and go.",
          ~S"""
          <.approval_card :if={@runs != []} id="live" label="Waiting for you" style="max-width: 20rem">
            <:page :for={run <- @runs} id={run.id} title={run.question}>
              <.input name={run.id} aria-label="Comment" placeholder="Add a comment" />
              <div>
                <.button size="sm" variant="solid" phx-click="settle" phx-value-id={run.id}>Approve</.button>
                <.button size="sm" phx-click="settle" phx-value-id={run.id}>Decline</.button>
              </div>
            </:page>
          </.approval_card>
          <.button :if={length(@runs) < 3} variant="ghost" size="sm" phx-click="arrive">
            A question arrives at the top
          </.button>
          """

  example :choices, "Choices", "With a word on each, and the one the agent would take.", ~S"""
  <.choices
    name="plan"
    label="How to ship"
    options={[
      %{label: "Ship tonight", value: "now", description: "Arrives before the weekend"},
      %{label: "Wait for the full case", value: "wait", description: "Saves $40 of freight"}
    ]}
    recommended="wait"
    other="Something else…"
  />
  """

  @keyboard [
    {["Tab"], "Goes through the answers and buttons of the page you see."},
    {["Enter"], "In a field goes on to the next question, or sends on the last one."}
  ]
  @accessibility [
    "After Continue or Skip the focus is on the next question, so it is read aloud. On the last page Skip closes the card and sends nothing.",
    "The answers are native radio buttons, checkboxes and fields.",
    "Without JavaScript all questions stand below each other, with one Send button."
  ]

  def init(socket), do: assign(socket, runs: tl(@runs))

  def handle_event("answer", %{"action" => "undo"}, socket),
    do: {:noreply, play(socket, :launch, [{0, done: nil}])}

  def handle_event("answer", %{"flavors_other" => _}, socket),
    do: {:noreply, play(socket, :launch, [{0, done: "Answers sent"}])}

  def handle_event("answer", _params, socket),
    do: {:noreply, LanternUI.send_toast(socket, :success, "The truck is booked.")}

  def handle_event("dismiss", _params, socket),
    do: {:noreply, play(socket, :launch, [{0, done: "Closed"}])}

  def handle_event("arrive", _params, socket) do
    ids = Enum.map(socket.assigns.runs, & &1.id)
    new = Enum.find(@runs, &(&1.id not in ids))
    {:noreply, assign(socket, runs: [new | socket.assigns.runs])}
  end

  def handle_event("settle", %{"id" => id}, socket),
    do: {:noreply, update(socket, :runs, fn runs -> Enum.reject(runs, &(&1.id == id)) end)}
end
