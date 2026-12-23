defmodule LanternDemoWeb.Examples.ActivityFeed do
  @moduledoc false
  use LanternDemoWeb.Site.Example

  example :live,
          "While work goes on",
          "New lines come in at the end, and the feed stays there until you scroll up.",
          ~S"""
          <.stack>
            <.activity_feed id="packing" label="Packing of order 1047" follow style="max-height: 14rem">
              <.activity_section label="Prepare">
                <:trailing>1m 12s</:trailing>
                <.activity_item icon="document" at={ago(200)}>Read the order</.activity_item>
                <.activity_item icon="user" highlighted at={ago(180)}>Use the small boxes, please</.activity_item>
                <.activity_item muted at={ago(170)}>The small boxes hold four cups each, so I need three of them.</.activity_item>
              </.activity_section>
              <.activity_section label="Pack">
                <:trailing><.relative_time id="packing-time" datetime={@started} format="elapsed" /> so far</:trailing>
                <.activity_item icon="x-mark" color="danger" code="label --printer 2 --order 1047" at={ago(90)}>
                  The printer has no paper
                </.activity_item>
                <.activity_item :for={{n, at} <- @boxes} id={"box-#{n}"} icon="check" color="success" at={at}>
                  Packed box {n}
                </.activity_item>
              </.activity_section>
            </.activity_feed>
            <div><.button size="sm" phx-click="pack">Pack a box</.button></div>
          </.stack>
          """

  example :empty, "Nothing yet", "Say what will be here.", ~S"""
  <.activity_feed id="none" label="Activity">
    <:empty>Nothing yet. The first step shows up here.</:empty>
  </.activity_feed>
  """

  example :day,
          "A finished day",
          "Without follow it is a log to read, from the first line.",
          ~S"""
          <.activity_feed id="day" label="Deliveries of Monday">
            <.activity_section label="Morning">
              <:trailing>2 stops</:trailing>
              <.activity_item icon="check" color="success" at={ago(29_000)}>Bakery in Mill Lane</.activity_item>
              <.activity_item icon="x-mark" color="danger" at={ago(27_000)}>Nobody at 12 Harbor Street</.activity_item>
            </.activity_section>
            <.activity_section label="Afternoon">
              <:trailing>1 stop</:trailing>
              <.activity_item icon="check" color="success" at={ago(12_000)}>12 Harbor Street, second try</.activity_item>
            </.activity_section>
          </.activity_feed>
          """

  @accessibility [
    "With follow, a screen reader hears each new line when it has time.",
    "The feed takes the focus, so the arrow keys scroll it."
  ]

  def init(socket) do
    assign(socket, started: ago(100), boxes: for(n <- 1..4, do: {n, ago(80 - n * 10)}))
  end

  def handle_event("pack", _params, socket) do
    boxes = socket.assigns.boxes
    {:noreply, assign(socket, boxes: boxes ++ [{length(boxes) + 1, DateTime.utc_now()}])}
  end

  def ago(seconds), do: DateTime.add(DateTime.utc_now(), -seconds)
end
