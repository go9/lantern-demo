defmodule LanternDemoWeb.Examples.ResultList do
  @moduledoc false
  use LanternDemoWeb.Site.Example

  example :known,
          "Before somebody decides",
          "A filled mark was checked. A dashed one is what somebody says, until you check it.",
          ~S"""
          <.result_list label="What is known about invoice 1047">
            <:result title="Total matches the order" status="done">$1,240.00</:result>
            <:result title="Bank account" status="failed">changed yesterday</:result>
            <:result title="Second signature" status="skipped">not needed below $5,000</:result>
            <:result title="Goods arrived" status="done" claimed={!@checked}>
              {if @checked, do: "12 of 12 counted", else: "the supplier says"}
            </:result>
          </.result_list>
          <.button size="sm" phx-click="check" style="margin-top: 12px">
            {if @checked, do: "Start again", else: "Count the goods"}
          </.button>
          """

  example :running, "While it goes on", "The marks move on as the results come in.", ~S"""
  <.result_list label="Import of prices">
    <:result title="Read the file" status="done">2,104 rows</:result>
    <:result title="Compare with last week" status="working">1,320 of 2,104</:result>
    <:result title="Approve the changes" status="waiting">Jonas</:result>
    <:result title="Publish" />
  </.result_list>
  """

  example :question,
          "Beside a question",
          "What a person needs to know before they press the button.",
          ~S"""
          <.card title="Publish the new price list?">
            <.result_list label="What is known about the price list">
              <:result title="No price below cost" status="done">2,104 rows</:result>
              <:result title="Shops were told" status="done" claimed>Jonas says</:result>
            </.result_list>
            <:footer><.button size="sm" variant="solid" navigate="/components/card">Publish</.button></:footer>
          </.card>
          """

  @accessibility [
    "A screen reader hears the mark as a word before each line, with \"said\" for what nobody checked."
  ]

  def init(socket), do: assign(socket, checked: false)

  def handle_event("check", _params, socket),
    do: {:noreply, update(socket, :checked, &(!&1))}
end
