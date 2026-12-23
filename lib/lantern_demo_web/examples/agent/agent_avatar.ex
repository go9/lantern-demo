defmodule LanternDemoWeb.Examples.Agent.AgentAvatar do
  @moduledoc false
  use LanternDemoWeb.Site.Example

  example :states, "States", "Idle, at work, and waiting for you.", ~S"""
  <div class="row">
    <.agent_avatar id="states-sm" name="Scoop Ops" size="sm" state={@states.state} />
    <.agent_avatar id="states-md" name="Scoop Ops" state={@states.state} />
    <.agent_avatar id="states-xl" name="Scoop Ops" size="xl" state={@states.state} />
    <span>{@states.label}</span>
  </div>
  """

  script(:states, [
    {0, state: "idle", label: "Idle · watching the shop"},
    {3200, state: "working", label: "Working · restocking pistachio"},
    {3200, state: "waiting", label: "Waiting for you · approve the order"}
  ])

  example :roster, "Names", "Each name grows its own marble.", ~S"""
  <div class="roster">
    <div :for={{name, state} <- @roster}>
      <.agent_avatar id={"roster-#{name}"} name={name} state={state} />
      <span>{name}</span>
    </div>
  </div>
  """

  example :seed, "Seed", "Another seed is another marble. The name stays.", ~S"""
  <div class="row">
    <.agent_avatar id="seed" name="Scoop Ops" seed={"scoop-#{@seed}"} size="lg" />
    <.button size="sm" class="lui-agent-btn" phx-click="shuffle">Shuffle</.button>
  </div>
  """

  @accessibility [
    "It is one image with the agent's name and, when it is not idle, its state.",
    "With reduced motion the balls stand still and the marble does not hop."
  ]

  def init(socket) do
    assign(socket,
      seed: 1,
      roster: [
        {"Scoop Ops", "idle"},
        {"Flavor Lab", "idle"},
        {"Books", "waiting"},
        {"Freezer Watch", "working"},
        {"Weekend Planner", "idle"}
      ]
    )
  end

  def handle_event("shuffle", _params, socket),
    do: {:noreply, assign(socket, seed: socket.assigns.seed + 1)}
end
