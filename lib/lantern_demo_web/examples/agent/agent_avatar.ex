defmodule LanternDemoWeb.Examples.Agent.AgentAvatar do
  @moduledoc false
  use LanternDemoWeb.Site.Example

  @states %{
    "idle" => "Idle · watching the shop",
    "working" => "Working · restocking pistachio",
    "waiting" => "Waiting for you · approve the order"
  }

  example :states, "States", "Idle, at work, and waiting for you.", ~S"""
  <div style="display: flex; flex-wrap: wrap; align-items: end; gap: 12px 20px; margin-bottom: 12px">
    <.agent_avatar
      :for={size <- ~w(sm md xl)}
      id={"states-#{size}"}
      name="Scoop Ops"
      size={size}
      state={@states.state}
    />
    <p>
      <strong>Scoop Ops</strong><br /> {@labels[@states.state]}
    </p>
  </div>
  <.tabs_list id="state" size="sm" active_tab={@states.state} role="radiogroup" aria-label="State">
    <:tab :for={state <- ~w(idle working waiting)} name={state} phx-click="state" phx-value-tab={state}>
      {String.capitalize(state)}
    </:tab>
  </.tabs_list>
  """

  script(:states, [{0, state: "idle"}, {3200, state: "working"}, {3200, state: "waiting"}])

  example :roster, "Names", "Each name grows its own marble.", ~S"""
  <div style="display: flex; flex-wrap: wrap; gap: 12px 24px">
    <div :for={{name, state} <- @roster} style="display: grid; justify-items: center; gap: 8px">
      <.agent_avatar id={"roster-#{name}"} name={name} state={state} />
      <span>{name}</span>
    </div>
  </div>
  """

  example :seed, "Seed", "Another seed is another marble. The name stays.", ~S"""
  <div style="display: flex; flex-wrap: wrap; align-items: center; gap: 10px">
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
      labels: @states,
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

  # The person takes over from the script.
  def handle_event("state", %{"tab" => state}, socket),
    do: {:noreply, play(socket, :states, [{0, state: state}])}

  def handle_event("shuffle", _params, socket),
    do: {:noreply, assign(socket, seed: socket.assigns.seed + 1)}
end
