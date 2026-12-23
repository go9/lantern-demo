defmodule LanternDemoWeb.Examples.Agent.LoadingState do
  @moduledoc false
  use LanternDemoWeb.Site.Example

  example :drive, "Drive", "The clock starts where the work started.", ~S"""
  <.loading_state id="drive" label={@drive.label} started_at={@drive.started_at} />
  """

  script(:drive, [
    {0, started_at: DateTime.utc_now(), label: "Reading 12 files"},
    {3000, label: "Comparing suppliers"},
    {3000, label: "Writing the report"}
  ])

  example :dots, "Dots", "The same wave with round cells.", ~S"""
  <.loading_state id="dots" variant="dots" label="Churning" started_at={@started_at} />
  """

  example :orbit, "Orbit", "A dot with a tail that runs round the edge.", ~S"""
  <.loading_state id="orbit" variant="orbit" label="Syncing contacts" started_at={@started_at} />
  """

  example :picture, "Something to look at", "For waits that take minutes.", ~S"""
  <.loading_state id="picture" label="Rendering your video" started_at={@started_at}>
    <img src="/waves.svg" alt="" />
  </.loading_state>
  """

  example :heard,
          "Is it still there?",
          "Say what it runs and when you last heard from it. When that is too long ago, it stands still.",
          ~S"""
          <.stack>
            <.loading_state id="heard" label="Running the checks" code="mix check --all" started_at={@started_at}>
              <:trailing>Heard from <.relative_time datetime={@heard_at} format="elapsed" /> ago</:trailing>
            </.loading_state>
            <.loading_state id="quiet" label="No word from the agent" state="quiet">
              <:trailing>Heard from <.relative_time datetime={@started_at} format="elapsed" /> ago</:trailing>
            </.loading_state>
          </.stack>
          """

  @accessibility [
    "Screen readers hear the label when it changes. They do not hear the clock.",
    "With reduced motion the cells and the label stand still. The clock goes on."
  ]

  def init(socket), do: assign(socket, started_at: ago(42), heard_at: ago(4))

  defp ago(seconds), do: DateTime.add(DateTime.utc_now(), -seconds)
end
