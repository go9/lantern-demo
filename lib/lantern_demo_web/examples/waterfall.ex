defmodule LanternDemoWeb.Examples.Waterfall do
  @moduledoc false
  use LanternDemoWeb.Site.Example

  example :build,
          "Steps of a build",
          "What ran, when, and for how long. Choose a step.",
          ~S"""
          <.waterfall
            label="Step"
            ticks={[%{label: "0s", pct: 0}, %{label: "30s", pct: 50}, %{label: "60s", pct: 100}]}
          >
            <.waterfall_lane
              :for={{name, status, left, width, time} <- @steps}
              label={name}
              status={status}
              left={left}
              width={width}
              bar_label={time}
              selected={name == @step}
              patch={"/components/waterfall?step=#{name}"}
            />
            <.waterfall_lane label="Deploy" status="pending" queued bar_label="Waiting" />
          </.waterfall>
          """

  example :request,
          "Calls of a request",
          "Without links, and with your own word for the status.",
          ~S"""
          <.waterfall
            label="Call"
            ticks={[%{label: "0 ms", pct: 0}, %{label: "200 ms", pct: 50}, %{label: "400 ms", pct: 100}]}
          >
            <.waterfall_lane label="Log in" left={0} width={12} bar_label="48 ms" status="done" />
            <.waterfall_lane
              label="Prices"
              left={12}
              width={63}
              bar_label="252 ms"
              status="warning"
              status_label="Slow"
            />
            <.waterfall_lane label="Stock" left={12} width={30} bar_label="120 ms" status="done" />
          </.waterfall>
          """

  example :details, "More in a lane", "An icon, a start time and a badge.", ~S"""
  <.waterfall label="Backup" ticks={[%{label: "02:00", pct: 0}, %{label: "03:00", pct: 100}]}>
    <.waterfall_lane label="Orders" at="02:00" width={35} bar_label="21 min" status="done">
      <:icon><.icon name="check" /></:icon>
    </.waterfall_lane>
    <.waterfall_lane
      label="Pictures"
      at="02:21"
      left={35}
      width={40}
      bar_label="24 min"
      status="danger"
    >
      <:icon><.icon name="x-mark" /></:icon>
      <.badge size="sm" color="danger">2 tries</.badge>
    </.waterfall_lane>
  </.waterfall>
  """

  @keyboard [{"Tab", "Goes to the next lane that is a link."}, {"Enter", "Opens it."}]
  @accessibility [
    "A screen reader hears the name, the status in words and the text of the bar.",
    "The drawing of the axis is hidden from it, so put the times in bar_label."
  ]

  def init(socket) do
    assign(socket,
      steps: [
        {"Install", "done", 0, 23, "14s"},
        {"Compile", "done", 23, 30, "18s"},
        {"Lint", "danger", 53, 10, "6s"},
        {"Test", "active", 53, 40, "24s"}
      ]
    )
  end

  def params(params, socket), do: assign(socket, step: params["step"] || "Test")
end
