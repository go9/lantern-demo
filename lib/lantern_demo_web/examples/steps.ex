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

  example :large,
          "On a page",
          "Names beside each other, each with a line and room for a button.",
          ~S"""
          <.steps size="lg" label="Setup of acme.example">
            <:step title="Domain" description="Yours since October" state="done" />
            <:step title="Website" description="Answers on acme.example" state="done" />
            <:step title="Mail" description="2 records are missing" state="waiting">
              <.button size="sm" phx-click="next">Check now</.button>
            </:step>
            <:step title="Backup" description="Starts after the mail" />
          </.steps>
          """

  example :small, "In a table", "A bar for each step, and one word.", ~S"""
  <.table>
    <.table_head><:col>Order</:col><:col>Progress</:col></.table_head>
    <.table_body>
      <.table_row :for={{order, at} <- [{"1032", 1}, {"1033", 3}, {"1034", 4}]}>
        <:cell>{order}</:cell>
        <:cell>
          <.steps size="sm" label={"Progress of order #{order}"}>
            <:step :for={{name, i} <- Enum.with_index(@names)} title={name} state={state(i, at)} />
          </.steps>
        </:cell>
      </.table_row>
    </.table_body>
  </.table>
  """

  @accessibility ["The step where it stands is the current step for a screen reader."]

  def init(socket), do: assign(socket, names: @names, at: 2)

  def handle_event("next", _params, socket),
    do: {:noreply, update(socket, :at, &rem(&1 + 1, length(@names) + 1))}

  def state(i, at) when i < at, do: "done"
  def state(i, at) when i == at, do: "current"
  def state(_i, _at), do: "todo"
end
