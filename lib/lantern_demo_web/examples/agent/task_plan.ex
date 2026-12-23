defmodule LanternDemoWeb.Examples.Agent.TaskPlan do
  @moduledoc false
  use LanternDemoWeb.Site.Example

  @steps [
    %{
      id: "sales",
      text: "Pull last summer's pistachio sales",
      doing: "Pulling last summer's pistachio sales",
      result: "1,284 tubs",
      ms: 1800
    },
    %{
      id: "weekends",
      text: "Compare scoop-shop weekends",
      doing: "Comparing scoop-shop weekends",
      result: "6 shops",
      ms: 2000
    },
    %{
      id: "draft",
      text: "Draft the restock order",
      doing: "Drafting the restock order",
      result: "38 tubs",
      ms: 1700
    },
    %{
      id: "send",
      text: "Send order to Frostline Supply",
      doing: "Sending order to Frostline Supply",
      result: "Sent",
      ms: 1200,
      ask: "Send 38 tubs of pistachio to Frostline Supply? They bill on delivery."
    },
    %{
      id: "post",
      text: "Post summary to #ops",
      doing: "Posting summary to #ops",
      result: "Slack",
      ms: 1400
    }
  ]

  example :watch, "Run", "The card that asks is the card that shows how it goes.", ~S"""
  <.task_plan
    id="watch"
    title="Restock pistachio for the weekend"
    state={@watch.state}
    started_at={@watch.started_at}
    finished_at={@watch.finished_at}
    on_run={JS.push("run", value: %{plan: "watch"})}
    on_stop={JS.push("stop", value: %{plan: "watch"})}
    on_restart={JS.push("restart", value: %{plan: "watch"})}
    on_approve={JS.push("approve", value: %{plan: "watch"})}
    on_skip={JS.push("skip", value: %{plan: "watch"})}
  >
    <:step
      :for={step <- @watch.steps}
      id={step.id}
      state={step[:state]}
      doing={step[:doing]}
      result={step[:result]}
      ask={step[:ask]}
    >
      {step.text}
    </:step>
  </.task_plan>
  """

  script(:watch, watch())

  example :plan, "Edit", "Rename, add, remove and drag the steps, then run your version.", ~S"""
  <.task_plan
    id="plan"
    title="Restock pistachio for the weekend"
    state={@plan.state}
    started_at={@plan.started_at}
    finished_at={@plan.finished_at}
    on_edit="edit"
    on_run="run"
    on_stop="stop"
    on_restart="restart"
    on_approve="approve"
    on_skip="skip"
  >
    <:step
      :for={step <- @plan.steps}
      id={step.id}
      state={step[:state]}
      doing={step[:doing]}
      result={step[:result]}
      ask={step[:ask]}
    >
      {step.text}
    </:step>
  </.task_plan>
  """

  example :finished, "Finished", "One line that opens to show the steps.", ~S"""
  <.task_plan
    id="finished"
    title="Send the week's invoices"
    state="done"
    started_at={~U[2026-12-01 09:00:00Z]}
    finished_at={~U[2026-12-01 09:01:12Z]}
  >
    <:step state="done" result="18 orders">Collect the orders</:step>
    <:step state="done" result="18 invoices">Write the invoices</:step>
    <:step state="skipped">Remind late payers</:step>
  </.task_plan>
  """

  @keyboard [
    {["Enter"], "In a step that is edited: adds one below."},
    {["Backspace"], "In an empty step: removes it."},
    {["ArrowUp"], "On a handle: moves the step up. ArrowDown moves it down."},
    {["Escape"], "Finishes editing."}
  ]
  @accessibility [
    "Screen readers hear when it runs, what it asks and when it is finished.",
    "Each mark says its state, and a step that was moved says its new place."
  ]

  def init(socket), do: assign(socket, plan: fresh(@steps))

  def handle_event("edit", %{"steps" => edited}, socket) do
    steps = for step <- edited, do: rename(step, socket.assigns.plan.steps)
    {:noreply, assign(socket, plan: fresh(steps))}
  end

  def handle_event(event, params, socket) when event in ~w(run stop restart approve skip) do
    name = if params["plan"] == "watch", do: :watch, else: :plan
    {:noreply, play(socket, name, frames(event, socket.assigns[name]))}
  end

  defp rename(%{"id" => id, "title" => title}, steps) do
    case Enum.find(steps, &(&1.id == id)) do
      %{text: ^title} = same ->
        same

      other ->
        %{id: id || "new-#{System.unique_integer([:positive])}", text: title, ms: 1500}
        |> Map.put(:ask, other && other[:ask] && title <> "?")
    end
  end

  defp fresh(steps) do
    steps = Enum.map(steps, &Map.delete(&1, :state))
    %{state: "proposed", steps: steps, started_at: nil, finished_at: nil}
  end

  # As on a real server, the steps move on one by one. Here the clock does the work.
  defp frames("run", plan) do
    [{0, Map.put(fresh(plan.steps), :started_at, DateTime.utc_now())} | go(plan.steps, 0, 0, 0)]
  end

  defp frames("stop", plan) do
    steps =
      for s <- plan.steps,
          do: if(s[:state] in ~w(running waiting), do: put(s, "stopped"), else: s)

    [{0, state: "stopped", steps: steps, finished_at: DateTime.utc_now()}]
  end

  defp frames("restart", plan), do: [{0, fresh(plan.steps)}]
  defp frames("approve", plan), do: work(plan.steps, waiting(plan), 0, 0)

  defp frames("skip", plan) do
    at = waiting(plan)
    go(List.update_at(plan.steps, at, &put(&1, "skipped")), at + 1, 0, 0)
  end

  defp waiting(plan), do: Enum.find_index(plan.steps, &(&1[:state] == "waiting"))

  defp go(steps, at, ms, passed) do
    case Enum.at(steps, at) do
      nil ->
        finished_at = DateTime.add(DateTime.utc_now(), passed, :millisecond)
        [{ms, state: "done", steps: steps, finished_at: finished_at}]

      %{ask: ask} when is_binary(ask) ->
        [{ms, state: "waiting", steps: List.update_at(steps, at, &put(&1, "waiting"))}]

      _step ->
        work(steps, at, ms, passed)
    end
  end

  defp work(steps, at, ms, passed) do
    %{ms: takes} = Enum.at(steps, at)
    running = List.update_at(steps, at, &put(&1, "running"))
    done = List.update_at(steps, at, &put(&1, "done"))
    [{ms, state: "running", steps: running} | go(done, at + 1, takes, passed + takes)]
  end

  defp put(step, state), do: Map.put(step, :state, state)

  # The same by itself: it runs after a moment, and somebody approves.
  defp watch do
    start = DateTime.add(DateTime.utc_now(), 1800, :millisecond)
    until_ask = go(@steps, 0, 0, 0)
    {_, asked} = List.last(until_ask)

    [{_, first} | rest] = until_ask
    [{_, approved} | last] = work(asked[:steps], 3, 0, 9300)

    [{0, fresh(@steps)}, {1800, [started_at: start] ++ first}] ++
      rest ++ [{2000, approved}] ++ last
  end
end
