defmodule LanternDemoWeb.Examples.Gantt do
  @moduledoc false
  use LanternDemoWeb.Site.Example

  example :jobs,
          "Jobs of a warehouse",
          "Zoom with the buttons, a pinch, or Ctrl or ⌘ and the wheel. Drag to move.",
          ~S"""
          <.gantt
            id="jobs"
            label="Jobs, problems first"
            now={@now}
            from={@oldest}
            marks={@marks}
            show_legend
          >
            <:actions>
              <.switch id="only-problems" name="only" label="Only problems" checked={@only} phx-click="only" />
            </:actions>
            <.gantt_row from={@oldest} id="stock" title="Stock count" open={@open} on_toggle="toggle" bars={thin(@count ++ @print)}>
              <:status>1 of 2 done</:status>
              <:trailing><.badge size="sm">2</.badge></:trailing>
            </.gantt_row>
            <.gantt_row
              :if={@open}
              from={@oldest}
              id="count"
              title="Count the shelves in hall B"
              navigate="/components/gantt#count"
              depth={1}
              bars={@count}
              pins={[
                %{at: ago(@now, 2), count: 2, label: "2 shelves without a code", navigate: "/components/gantt#pins"},
                %{at: ago(@now, 1.8), count: 1, label: "1 wrong price", navigate: "/components/gantt#price"}
              ]}
            >
              <:status>Two shelves have no code</:status>
            </.gantt_row>
            <.gantt_row :if={@open} from={@oldest} id="print" title="Print labels" depth={1} bars={@print} />
            <.gantt_heading :if={!@only}>On its own</.gantt_heading>
            <.gantt_row :if={!@only} from={@oldest} id="import" title="Import of prices" bars={@import}>
              <:status>Every night at two</:status>
            </.gantt_row>
            <.gantt_row :if={!@only} from={@oldest} id="later" title="4 jobs that have not started" muted />
            <:legend color="accent">Running</:legend>
            <:legend color="accent" variant="striped">Waiting for a printer</:legend>
            <:legend color="success">Done</:legend>
            <:legend color="danger" variant="soft">Failed</:legend>
            <:legend color="danger" variant="pin">Needs somebody</:legend>
          </.gantt>
          """

  example :people,
          "Who is where",
          "Rows can be people, rooms or machines. A bar that is a link opens its page.",
          ~S"""
          <.gantt id="people" label="Visits today" now={@now} from={ago(@now, 12)}>
            <.gantt_row
              :for={{name, bars} <- @visits}
              from={ago(@now, 12)}
              id={"visits-#{name}"}
              title={name}
              bars={bars}
            />
          </.gantt>
          """

  example :loading,
          "While it loads",
          "With loading, the chart keeps the place of its rows, so nothing jumps when they come.",
          ~S"""
          <.gantt
            id="slow"
            label="Visits"
            now={@now}
            from={ago(@now, 12)}
            marks={Enum.take(@marks, 6)}
            loading={@loading && length(@visits)}
          >
            <.gantt_row
              :for={{name, bars} <- @visits}
              from={ago(@now, 12)}
              id={"slow-#{name}"}
              title={name}
              bars={bars}
            >
              <:status>Visits: {length(bars)}</:status>
            </.gantt_row>
          </.gantt>
          <p><.button size="sm" phx-click="load" disabled={@loading}>Load again</.button></p>
          """

  example :empty, "Nothing yet", "Say what will be here.", ~S"""
  <.gantt id="none" label="Jobs" now={@now} from={ago(@now, 24)}>
    <:empty>Start a job and it shows up here.</:empty>
  </.gantt>
  """

  @keyboard [
    {["+"], "Zoom in, when the focus is in the chart. - zooms out."},
    {["0"], "Show the whole history."},
    {["←"], "On the small map: go back in time. → goes forward."},
    {["Tab"], "Go through the links of the bars and the pins."}
  ]
  @accessibility [
    "Every bar has a name. Its tooltip also shows when it has the focus.",
    "The small map is a slider that says which days are on screen."
  ]

  def init(socket) do
    now = DateTime.utc_now(:second)

    assign(socket,
      now: now,
      oldest: ago(now, 40 * 24),
      open: true,
      loading: false,
      only: false,
      marks:
        for(i <- 1..60, do: %{at: ago(now, i * i / 4), color: if(rem(i, 9) == 0, do: "danger")}),
      count: [
        bar(now, 9, 6.5, "Count, failed", "Count\nFailed after 2.5 h",
          color: "danger",
          variant: "soft"
        ),
        bar(now, 4, nil, "Count, running", "Count\nRunning for 4 h",
          color: "accent",
          live: true,
          navigate: "/components/gantt#count",
          parts: [
            %{label: "Scan", from: ago(now, 4)},
            %{label: "Compare", from: ago(now, 2.2)},
            %{label: "Review", from: ago(now, 0.6)}
          ]
        )
      ],
      visits: [
        {"Mira",
         [
           bar(now, 10, 8, "Bakery", "Bakery\n2 h",
             color: "success",
             navigate: "/components/gantt#bakery"
           ),
           bar(now, 3, nil, "Harbor, on site", "Harbor\nOn site for 3 h",
             color: "accent",
             live: true
           )
         ]},
        {"Jonas", [bar(now, 7, 2, "School", "School\n5 h", color: "success")]}
      ],
      print: [
        bar(now, 16, 13, "Labels, done", "Labels\nDone in 3 h", color: "success"),
        bar(now, 5, 1, "Labels, waiting", "Labels\nWaited 4 h for a printer",
          color: "accent",
          variant: "striped"
        )
      ],
      import:
        for(
          day <- 0..39,
          do:
            bar(now, day * 24 + 7, day * 24 + 6, "Import, done", "Import\nDone in 1 h",
              color: "success"
            )
        )
    )
  end

  def handle_event("load", _params, socket) do
    Process.send_after(self(), "loaded", 1500)
    {:noreply, assign(socket, loading: true)}
  end

  def handle_event("loaded", _params, socket), do: {:noreply, assign(socket, loading: false)}

  def handle_event("toggle", _params, socket), do: {:noreply, update(socket, :open, &(!&1))}
  def handle_event("only", _params, socket), do: {:noreply, update(socket, :only, &(!&1))}

  defp bar(now, from, to, label, tip, look),
    do:
      Map.merge(
        %{from: ago(now, from), to: to && ago(now, to), label: label, tip: tip},
        Map.new(look)
      )

  defp thin(bars),
    do: for(bar <- bars, do: bar |> Map.drop([:parts, :live]) |> Map.put(:size, "sm"))

  defp ago(now, hours), do: DateTime.add(now, -round(hours * 3600))
end
