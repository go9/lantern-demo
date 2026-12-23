defmodule LanternDemoWeb.Examples.Agent.TaskRows do
  @moduledoc false
  use LanternDemoWeb.Site.Example

  example :capsules, "Capsules", "Open a row: it stays open while its state changes.", ~S"""
  <.task_rows>
    <.task_row id="verify" state="done">
      Verified vendor records
      <:end>12 suppliers</:end>
      <:step detail="12/12">Matched tax and contact IDs</:step>
      <:step detail="0">Flagged stale records</:step>
    </.task_row>
    <.task_row id="index" state="running" rank={2} open={@capsules.open}>
      Build reorder task list
      <:end>7 SKUs</:end>
      <:step detail="3 files">Reading POS export</:step>
      <:step detail="68%">Scoring stockout risk</:step>
    </.task_row>
    <.task_row id="draft" state={@capsules.state} rank={3}>
      Draft supplier emails
      <:end>2 messages</:end>
      <:step detail="draft">Cone supplier follow-up</:step>
      <:step detail="draft">Pistachio reorder note</:step>
    </.task_row>
  </.task_rows>
  """

  script(:capsules, [
    {0, state: "todo", open: false},
    {1500, open: true},
    {2400, open: false, state: "retrying"},
    {1400, state: "done"}
  ])

  example :list, "List", "The same rows in one card, with a clock for each.", ~S"""
  <.task_rows variant="list">
    <.task_row
      id="tests"
      state="done"
      started_at={@list.started_at}
      finished_at={DateTime.add(@list.started_at, 42)}
    >
      Run the tests
      <:step detail="212">Unit tests</:step>
      <:step detail="18">Browser tests</:step>
    </.task_row>
    <.task_row
      id="deploy"
      state={@list.state}
      rank={2}
      started_at={@list.started_at}
      finished_at={@list.finished_at}
    >
      Deploy to staging
      <:step detail="1.2 s">Built the release</:step>
      <:step detail="2/2">Replaced the machines</:step>
    </.task_row>
    <.task_row id="notes" state="failed">Write the release notes</.task_row>
  </.task_rows>
  """

  script(:list, [
    {0, state: "running", started_at: DateTime.add(DateTime.utc_now(), -58), finished_at: nil},
    {4000, state: "done", finished_at: DateTime.add(DateTime.utc_now(), 4)}
  ])

  example :alone,
          "One row",
          "In a list of your own, with links, a second line and buttons.",
          ~S"""
          <.task_row id="key" rank={1}>
            <.link href="#example-alone">Set the API key</.link>
            <:meta>The preview needs one</:meta>
            <:end><.button size="sm" phx-click="set value">Set value</.button></:end>
          </.task_row>
          <.task_row id="copy" rank={2} state="running">
            Copy the staging database
            <:meta>About two minutes</:meta>
          </.task_row>
          <.task_row id="mail">
            <:lead><.icon name="exclamation-circle" /></:lead>
            Mail is held back
          </.task_row>
          """

  @keyboard [{["Enter"], "Opens or closes the focused row."}]
  @accessibility [
    "Screen readers hear the name and the new state when a task fails or is done.",
    "A row with steps is a button, so its name cannot hold a link."
  ]
end
