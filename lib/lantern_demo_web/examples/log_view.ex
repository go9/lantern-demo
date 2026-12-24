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

  example :trace,
          "Thousands of lines",
          "Truncate keeps each line to one row, and the browser draws only those on screen. Turning Follow on goes to the end.",
          ~S"""
          <.log_view id="trace" follow={@follow} truncate style="height: 12rem">
            <:actions>
              <.button_group aria-label="Kinds" style="margin-inline-end: auto">
                <.button
                  :for={{kind, icon} <- [{"web", "window"}, {"jobs", "clock"}]}
                  size="xs"
                  pressed={kind in @kinds}
                  phx-click="kind"
                  phx-value-kind={kind}
                >
                  <.icon name={icon} /> {String.capitalize(kind)}
                </.button>
              </.button_group>
              <.switch id="trace-follow" name="follow" label="Follow" size="sm" checked={@follow} phx-click="follow" />
            </:actions>
            <.log_line
              :for={n <- 1..2000}
              :if={kind(n) in @kinds}
              id={"trace-#{n}"}
              at={"15:#{rem(n, 60) |> to_string() |> String.pad_leading(2, "0")}"}
              text={"Step #{n}: read the list of orders, took the ones that were paid, and put them in the queue for the printer in hall B"}
            >
              <:leading><.icon name={if kind(n) == "web", do: "window", else: "clock"} /></:leading>
              <:detail :if={n > 1990}><pre>{"{\"step\": #{n}}"}</pre></:detail>
            </.log_line>
            <:empty>No lines of these kinds.</:empty>
          </.log_view>
          """

  def kind(n), do: if(rem(n, 3) == 0, do: "jobs", else: "web")

  def init(socket) do
    assign(socket,
      follow: false,
      kinds: ~w(web jobs),
      lines: [
        line(1, "info", "GET /orders 200 in 18 ms"),
        line(2, "error", "POST /refunds 502 from payments")
      ]
    )
  end

  def handle_event("follow", _params, socket), do: {:noreply, update(socket, :follow, &(!&1))}

  def handle_event("kind", %{"kind" => kind}, socket) do
    {:noreply,
     update(socket, :kinds, &if(kind in &1, do: List.delete(&1, kind), else: [kind | &1]))}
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
