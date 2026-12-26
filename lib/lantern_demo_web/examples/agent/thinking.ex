defmodule LanternDemoWeb.Examples.Agent.Thinking do
  @moduledoc false
  use LanternDemoWeb.Site.Example

  @steps [
    %{text: "Reading flavor briefs"},
    %{text: "Scanning supplier lists"},
    %{text: "Comparing tasting notes", detail: "6 flavors"},
    %{text: "Writing the scoop report"}
  ]
  @thoughts [
    %{text: "Summer demand spikes for stone fruit. Peach and apricot lead."},
    %{text: "I should check cone inventory before I promote a waffle bowl special."}
  ]
  @pages [
    %{text: "Waffle cones by the case", detail: "joycone.com", href: "https://joycone.com"},
    %{
      text: "Cone suppliers compared",
      detail: "webstaurantstore.com",
      href: "https://www.webstaurantstore.com"
    },
    %{text: "Small batch cones", detail: "thekonery.com", href: "https://thekonery.com"}
  ]
  @tools [
    %{id: 1, name: "Read", target: "flavors.ts"},
    %{id: 2, name: "Edit", target: "ChurnSchedule.tsx", added: 74, removed: 41},
    %{id: 3, name: "Run", target: "npm run freeze"}
  ]

  example :steps, "Steps", "It folds up when the agent is done. Your own click wins.", ~S"""
  <.thinking id="steps" state={@steps.state} open={@steps.open} label={@steps.label}>
    <:step :for={step <- @steps.steps} detail={step[:detail]}>{step.text}</:step>
  </.thinking>
  """

  script(:steps, frames(@steps, "Thinking", "Thought for 4 seconds"))

  example :line,
          "One line in a chat",
          "It names the work of the moment, and folds the rest away.",
          ~S"""
          <.thinking
            id="line"
            open={false}
            state={@line.state}
            label={@line.label}
            started_at={@line.started_at}
            finished_at={@line.finished_at}
          >
            <:step :for={step <- @line.steps} detail={step.took}>{step.text}</:step>
          </.thinking>
          """

  script(:line, line_frames())

  example :reasoning, "Reasoning", "Whole sentences.", ~S"""
  <.thinking
    id="reasoning"
    variant="reasoning"
    state={@reasoning.state}
    open={@reasoning.open}
    label={@reasoning.label}
  >
    <:step :for={step <- @reasoning.steps}>{step.text}</:step>
  </.thinking>
  """

  script(:reasoning, frames(@thoughts, "Thinking", "Thought for 4 seconds"))

  example :search, "Search", "What it looked for and the pages it read.", ~S"""
  <.thinking
    id="search-trace"
    variant="search"
    state={@search.state}
    open={@search.open}
    label={@search.label}
    query="best waffle cone supplier"
    more={if @search.state == "done", do: 7}
  >
    <:step :for={page <- @search.steps} href={page.href} detail={page.detail}>{page.text}</:step>
  </.thinking>
  """

  script(:search, frames(@pages, "Searching the web", "Searched the web"))

  example :coding, "Coding", "Files and commands. Choose one to see what it did.", ~S"""
  <.thinking
    id="coding"
    variant="coding"
    state={@coding.state}
    open={@coding.open}
    label={@coding.label}
  >
    <:step
      :for={tool <- @coding.steps}
      detail={tool.target}
      added={tool[:added]}
      removed={tool[:removed]}
      selected={tool.id == @shown}
      on_click={JS.push("show", value: %{id: tool.id})}
    >
      {tool.name}
    </:step>
  </.thinking>
  """

  script(:coding, frames(@tools, "Running tools", "Ran 3 tools"))

  example :failed, "A step that failed", "The open attribute says whether it starts open.", ~S"""
  <.thinking id="failed" state="failed" open label="Could not finish the order">
    <:step>Reading the price list</:step>
    <:step state="failed" detail="no answer after 30 seconds">Asking Cedar Farms</:step>
  </.thinking>
  """

  @keyboard [
    {["Enter"], "Opens or closes the steps, or uses the focused step."},
    {["Tab"], "Goes to the first step that is a link or a button. Closed steps are skipped."}
  ]
  @accessibility [
    "Screen readers hear the label when it changes, and not every step.",
    "The step the agent is on is marked with aria-current."
  ]

  def init(socket), do: assign(socket, shown: nil)

  def handle_event("show", %{"id" => id}, socket),
    do: {:noreply, assign(socket, shown: if(id != socket.assigns.shown, do: id))}

  defp line_frames do
    now = DateTime.utc_now()

    steps = [
      %{text: "Read the price list", took: "1s"},
      %{text: "Asked three suppliers", took: "2s"},
      %{text: "Compared the prices", took: "1s"}
    ]

    [
      {0, state: "working", label: "Reading the price list", steps: []},
      {0, started_at: now, finished_at: nil},
      {1200, label: "Asking three suppliers", steps: Enum.take(steps, 1)},
      {1600, label: "Comparing the prices", steps: Enum.take(steps, 2)},
      {1200, state: "done", label: "Worked for", steps: steps, finished_at: DateTime.add(now, 4)}
    ]
  end

  # A line first, then two steps, then the rest, and shut again after a moment.
  defp frames(steps, working, done) do
    [
      {0, state: "working", label: working, open: false, steps: []},
      {800, open: true},
      {600, steps: Enum.take(steps, 2)},
      {1800, steps: steps, label: done, state: "done"},
      {2600, open: false}
    ]
  end
end
