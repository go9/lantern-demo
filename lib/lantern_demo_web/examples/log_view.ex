defmodule LanternDemoWeb.Examples.LogView do
  @moduledoc false
  use LanternDemoWeb.Site.Example

  example :lines, "Lines", "The severity colors the line and is read out too.", ~S"""
  <.log_view id="api-log" label="api">
    <:actions><.button size="xs" phx-click="retry">Retry the refund</.button></:actions>
    <.log_line :for={{at, severity, text} <- @lines} at={at} severity={severity}>{text}</.log_line>
  </.log_view>
  """

  example :detail, "With details", "Fold a stack trace under its line.", ~S"""
  <.log_view id="worker-log" label="worker">
    <.log_line at="14:02:09" channel="mail" severity="error" meta="412 ms">
      Could not send the receipt
      <:detail>connection refused: smtp.example.com:587</:detail>
    </.log_line>
    <.log_line at="14:02:14" channel="mail" severity="success" meta="96 ms">
      Receipt sent
    </.log_line>
  </.log_view>
  """

  example :wrap,
          "Long lines",
          "A long line scrolls inside the view. Set wrap to break it instead.",
          ~S"""
          <.log_view id="build-log" label="build" wrap>
            <.log_line at="14:00:51">
              docker build --pull --platform linux/amd64 --build-arg VERSION=4f1c2ab --tag registry.example.com/web:4f1c2ab --file Dockerfile .
            </.log_line>
          </.log_view>
          """

  def init(socket) do
    assign(socket,
      lines: [
        {"14:02:07", "info", "GET /orders 200 in 18 ms"},
        {"14:02:09", "error", "POST /refunds 502 from payments"}
      ]
    )
  end

  # Repeated clicks do not grow the list without end.
  def handle_event("retry", _params, socket) do
    line = {"14:02:11", "success", "POST /refunds 200 in 240 ms"}
    {:noreply, update(socket, :lines, &Enum.uniq(&1 ++ [line]))}
  end
end
