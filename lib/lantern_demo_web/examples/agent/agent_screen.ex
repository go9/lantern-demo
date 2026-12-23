defmodule LanternDemoWeb.Examples.Agent.AgentScreen do
  @moduledoc false
  use LanternDemoWeb.Site.Example

  example :live,
          "Live",
          "Open it, record a task, and close it: the card keeps the red clock.",
          ~S"""
          <.agent_screen
            id="live"
            name="Agent"
            connecting={@live.connecting}
            cursor={@live.cursor}
            recording_since={@recording_since}
          >
            <img src="/agent-screen.svg" alt="" />
            <:actions>
              <.button :if={!@recording_since} size="sm" class="lui-agent-btn" phx-click="record">
                <svg class="lui-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                  <circle cx="12" cy="12" r="9" />
                  <circle cx="12" cy="12" r="3.5" fill="currentColor" stroke="none" />
                </svg>
                Teach a task
              </.button>
              <.button
                :if={@recording_since}
                size="sm"
                variant="solid"
                color="danger"
                class="lui-agent-btn"
                phx-click="stop"
              >
                <svg class="lui-icon" viewBox="0 0 24 24" fill="currentColor">
                  <rect x="4" y="4" width="16" height="16" rx="3" />
                </svg>
                End
              </.button>
            </:actions>
          </.agent_screen>
          """

  script(:live, [
    {0, connecting: true, cursor: nil},
    {1800, connecting: false, cursor: {42, 53}},
    {2000, cursor: {66, 34}},
    {1600, cursor: {42, 53}}
  ])

  example :connecting, "Connecting", "Until there is something to see.", ~S"""
  <.agent_screen id="connecting" name="Agent" connecting />
  """

  example :recorded, "Recorded", "The red clock runs from the time you give it.", ~S"""
  <.agent_screen id="recorded" name="Scoop Ops" recording_since={@since}>
    <img src="/agent-screen.svg" alt="" />
  </.agent_screen>
  """

  @keyboard [
    {["Enter"], "Opens the large view."},
    {["Escape"], "Closes it. The focus goes back to the card."}
  ]
  @accessibility [
    "The large view is a modal dialog: the page behind it cannot be reached.",
    "Screen readers hear when it connects and when a recording starts."
  ]

  def init(socket), do: assign(socket, recording_since: nil, since: DateTime.utc_now())

  def handle_event("record", _params, socket),
    do: {:noreply, assign(socket, recording_since: DateTime.utc_now())}

  def handle_event("stop", _params, socket),
    do: {:noreply, assign(socket, recording_since: nil)}
end
