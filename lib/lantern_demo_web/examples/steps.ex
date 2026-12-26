defmodule LanternDemoWeb.Examples.Steps do
  @moduledoc false
  use LanternDemoWeb.Site.Example

  @names ~w(Paid Picked Packed Labeled Sent Delivered)

  example :order, "Progress of an order", "Press Next to move it on.", ~S"""
  <.stack>
    <.steps label="Progress of the order">
      <:step :for={{name, i} <- Enum.with_index(@names)} state={state(i, @at)} pulse={i == @at}>{name}</:step>
    </.steps>
    <div><.button size="sm" phx-click="next">Next</.button></div>
  </.stack>
  """

  example :content,
          "What to do",
          "With a title the steps are numbered, and what each one needs stands under it.",
          ~S"""
          <.steps label="Connect the calendar">
            <:step title="Create a key" description="It only has to read." state="done">
              <.button size="sm" phx-click={LanternUI.open("calendar-settings")}>Open the settings</.button>
            </:step>
            <:step title="Paste the key" description="Checked as soon as you paste it." state="current">
              <.input id="calendar-key" name="key" value="" aria-label="Key" />
            </:step>
            <:step title="Choose a calendar" description="Shown after the check." />
          </.steps>
          <.modal id="calendar-settings" title="Your key" size="sm">cal_8f2k</.modal>
          """

  example :states,
          "Every state",
          "Color is not the only sign: a screen reader hears the state too.",
          ~S"""
          <.steps label="Every state">
            <:step state="done">Done</:step>
            <:step state="current">Current</:step>
            <:step state="waiting">Waiting</:step>
            <:step state="failed">Failed</:step>
            <:step state="stopped">Stopped</:step>
            <:step>To do</:step>
          </.steps>
          """

  example :card,
          "In a card",
          "Three steps fit beside a title. In a narrow box they go on the next line.",
          ~S"""
          <.card title="Return of order 1032">
            <.steps label="Progress of the return">
              <:step state="done">Received</:step>
              <:step state="waiting">Checked by a person</:step>
              <:step>Refunded</:step>
            </.steps>
          </.card>
          """

  @accessibility ["The step where it stands is the current step for a screen reader."]

  def init(socket), do: assign(socket, names: @names, at: 2)

  def handle_event("next", _params, socket),
    do: {:noreply, update(socket, :at, &rem(&1 + 1, length(@names) + 1))}

  def state(i, at) when i < at, do: "done"
  def state(i, at) when i == at, do: "current"
  def state(_i, _at), do: "todo"
end
