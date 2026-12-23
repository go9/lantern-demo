defmodule LanternDemoWeb.Examples.LogView do
  @moduledoc false
  use LanternDemoWeb.Site.Example

  example :lines,
          "New lines",
          "The view stays at the last line, unless you scroll up. The severity is read out too.",
          ~S"""
          <.log_view id="api-log" label="api" follow copy style="height: 9rem">
            <:actions><.button size="xs" phx-click="retry">Retry the refund</.button></:actions>
            <.log_line
              :for={line <- @lines}
              id={line.id}
              at={line.at}
              severity={line.severity}
              text={line.text}
            />
          </.log_view>
          """

  example :detail, "With details", "Fold a stack trace under its line.", ~S"""
  <.log_view id="worker-log" label="worker">
    <.log_line
      id="mail-1"
      at="14:02:09"
      channel="mail"
      severity="error"
      meta="412 ms"
      text="Could not send the receipt"
    >
      <:detail><pre>connection refused: smtp.example.com:587
    at Mailer.deliver/2
    at Orders.send_receipt/1</pre></:detail>
    </.log_line>
    <.log_line at="14:02:14" channel="mail" severity="success" meta="96 ms" text="Receipt sent" />
  </.log_view>
  """

  example :wrap,
          "Long lines",
          "A long line scrolls inside the view. Set wrap to break it instead.",
          ~S"""
          <.log_view id="build-log" label="build" wrap>
            <.log_line
              at="14:00:51"
              text="docker build --pull --platform linux/amd64 --build-arg VERSION=4f1c2ab --tag registry.example.com/web:4f1c2ab --file Dockerfile ."
            />
          </.log_view>
          """

  def init(socket) do
    assign(socket,
      lines: [
        line(1, "info", "GET /orders 200 in 18 ms"),
        line(2, "error", "POST /refunds 502 from payments")
      ]
    )
  end

  # The list does not grow without end.
  def handle_event("retry", _params, socket) do
    n = List.last(socket.assigns.lines).n + 1

    new =
      if rem(n, 2) == 1,
        do: line(n, "neutral", "retrying in 2 s"),
        else: line(n, "success", "POST /refunds 200 in 240 ms")

    {:noreply, update(socket, :lines, &Enum.take(&1 ++ [new], -50))}
  end

  defp line(n, severity, text),
    do: %{n: n, id: "api-#{n}", at: "14:02:#{10 + rem(n, 50)}", severity: severity, text: text}
end
