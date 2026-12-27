defmodule LanternDemoWeb.Examples.TimeStrip do
  @moduledoc false
  use LanternDemoWeb.Site.Example

  @start ~U[2026-12-01 14:00:00Z]

  example :choose,
          "Choose a part",
          "Drag over the strip, or press a step. The log shows only that time.",
          ~S"""
          <.time_strip
            id="release"
            label="The release in time"
            from={@from}
            to={@to}
            steps={@steps}
            bars={@bars}
            range={@range}
            on_range="range"
          >
            <:trailing color="warning">Approval <small>2h</small></:trailing>
            <:legend color="info">Commands</:legend>
            <:legend color="info" variant="striped">Waiting for checks</:legend>
            <:legend color="danger">Failed</:legend>
          </.time_strip>
          <.log_view id="release-log" label="Log" truncate style="margin-top: 1rem">
            <.log_line
              :for={line <- @lines}
              id={line.id}
              at={line.from}
              text={line.text}
              meta={line.took}
              severity={line.severity}
              bar={line.bar}
            />
          </.log_view>
          """

  example :running,
          "Still running",
          "It ends now, and the step it is on has another color.",
          ~S"""
          <.time_strip
            id="import"
            label="The import in time"
            from={DateTime.add(@now, -9, :minute)}
            to={@now}
            steps={[
              %{
                label: "Read",
                text: "4m",
                from: DateTime.add(@now, -9, :minute),
                to: DateTime.add(@now, -5, :minute),
                color: "success"
              },
              %{
                label: "Write",
                text: "5m so far",
                from: DateTime.add(@now, -5, :minute),
                to: @now,
                color: "info"
              }
            ]}
          />
          """

  example :look,
          "Only to look at",
          "Without on_range nothing can be pressed, and axis takes the clock away.",
          ~S"""
          <.time_strip
            id="backup"
            label="The backup in time"
            axis={false}
            from={~U[2026-12-01 02:00:00Z]}
            to={~U[2026-12-01 02:50:00Z]}
            steps={[
              %{
                label: "Orders",
                text: "20m",
                from: ~U[2026-12-01 02:00:00Z],
                to: ~U[2026-12-01 02:20:00Z],
                color: "success"
              },
              %{
                label: "Pictures",
                text: "30m",
                from: ~U[2026-12-01 02:20:00Z],
                to: ~U[2026-12-01 02:50:00Z],
                color: "info"
              }
            ]}
          />
          """

  @keyboard [
    {"Tab", "Goes to the next step."},
    {"Enter", "Chooses it, and once more the whole time."},
    {"Escape", "Lets go of a drag."}
  ]
  @accessibility [
    "A screen reader hears each step with its tip, so say there that it failed.",
    "The bars are only a drawing: put what they show on the page in words too, such as in a log."
  ]

  # {what, from and to in seconds, color, variant}
  @work [
    {"npm ci", 0, 40, "info", nil},
    {"mix compile", 45, 130, "info", nil},
    {"mix test: 2 failed", 130, 250, "danger", nil},
    {"mix test", 300, 430, "info", nil},
    {"Waiting for the checks", 430, 720, "info", "striped"}
  ]

  def init(socket) do
    steps =
      for {label, text, from, to, color} <- [
            {"Build", "2m 10s", 0, 130, "success"},
            {"Test", "2m", 130, 250, "danger"},
            {"Test again", "3m", 250, 430, "success"},
            {"Checks", "4m 50s", 430, 720, "success"}
          ] do
        tip = "#{label}, #{text}" <> if(color == "danger", do: ", failed", else: "")
        %{label: label, text: text, from: at(from), to: at(to), color: color, tip: tip}
      end

    bars =
      for {text, from, to, color, variant} <- @work,
          do: %{from: at(from), to: at(to), color: color, variant: variant, tip: text}

    socket
    |> assign(now: DateTime.utc_now(:second))
    |> assign(from: at(0), to: at(720), steps: steps, bars: bars)
    |> choose(nil)
  end

  def handle_event("range", %{"from" => from, "to" => to}, socket) do
    with {:ok, from, _} <- DateTime.from_iso8601(from || ""),
         {:ok, to, _} <- DateTime.from_iso8601(to || "") do
      {:noreply, choose(socket, {from, to})}
    else
      _ -> {:noreply, choose(socket, nil)}
    end
  end

  # The lines that were busy in that time, each with its bar on it.
  defp choose(socket, range) do
    {start, stop} = range || {at(0), at(720)}
    all = max(DateTime.diff(stop, start, :millisecond), 1)

    share =
      &((DateTime.diff(at(&1), start, :millisecond) / all * 100) |> max(0.0) |> min(100.0))

    lines =
      for {{text, from, to, color, variant}, i} <- Enum.with_index(@work),
          DateTime.before?(at(from), stop) and DateTime.after?(at(to), start) do
        %{
          id: "release-#{i}",
          from: at(from),
          text: text,
          took: "#{to - from}s",
          severity: if(color == "danger", do: "error", else: "neutral"),
          bar: %{
            left: share.(from),
            width: share.(to) - share.(from),
            color: color,
            variant: variant
          }
        }
      end

    assign(socket, range: range, lines: lines)
  end

  defp at(seconds), do: DateTime.add(@start, seconds)
end
