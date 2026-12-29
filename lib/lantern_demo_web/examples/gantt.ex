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

  example :decide,
          "Rows that need an answer",
          "A button in the row answers at once. Press a name to read the question, or a heading to fold its group.",
          ~S"""
          <.gantt id="decide" label="Deliveries" now={@now} from={ago(@now, 72)}>
            <.gantt_heading id="group-yours" open={"group-yours" not in @closed} on_toggle="fold">
              Needs you
            </.gantt_heading>
            <.gantt_row
              :for={ask <- @asks}
              :if={"group-yours" not in @closed}
              from={ago(@now, 72)}
              id={ask.id}
              title={ask.title}
              on_open="open"
              bars={ask.bars}
              earlier_label="Show the delay"
            >
              <:leading><.status_glyph status={ask.status} /></:leading>
              <:note>{ask.customer}</:note>
              <:status :if={ask.id != @asked}>{ask.short}</:status>
              <:content :if={ask.id == @asked}>{ask.question}</:content>
              <:actions>
                <.button
                  size="xs"
                  variant={if ask.id == @asked, do: "solid", else: "outline"}
                  phx-click="answer"
                  phx-value-id={ask.id}
                >{ask.answer}</.button>
              </:actions>
            </.gantt_row>
            <.gantt_heading id="group-road" open={"group-road" not in @closed} on_toggle="fold">
              On the road
            </.gantt_heading>
            <.gantt_row
              :if={"group-road" not in @closed}
              from={ago(@now, 72)}
              id="harbor"
              title="Tour to the harbor"
              bars={@tour}
            >
              <:leading><.status_glyph status="working" /></:leading>
              <:note>Truck 4</:note>
              <:status>3 of 7 stops</:status>
            </.gantt_row>
            <:legend color="primary" variant="outline">Waits for you</:legend>
            <:legend color="info">On the road</:legend>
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

  example :timeless,
          "Before anything has run",
          "With timeless there is no axis, map or zoom, and the rows take the whole width. Once a job starts, the same chart shows its time.",
          ~S"""
          <.gantt id="before" label="Jobs" now={@now} from={ago(@now, 6)} timeless={!@started}>
            <:actions>
              <.button size="xs" phx-click="start">
                {if @started, do: "Reset", else: "Start a job"}
              </.button>
            </:actions>
            <.gantt_row
              from={ago(@now, 6)}
              id="before-import"
              title="Import of prices"
              bars={if @started, do: @started_bars, else: []}
            >
              <:leading><.status_glyph status={if @started, do: "working", else: "todo"} /></:leading>
              <:status>{if @started, do: "Running", else: "Ready to run"}</:status>
              <:actions :if={!@started}>
                <.button size="xs" phx-click="start">Run now</.button>
              </:actions>
            </.gantt_row>
            <.gantt_row from={ago(@now, 6)} id="before-labels" title="Print labels">
              <:leading><.status_glyph status="todo" /></:leading>
              <:status>Waits for the import</:status>
            </.gantt_row>
          </.gantt>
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
      started: false,
      started_bars: [
        bar(now, 1, nil, "Import, running", "Import\nRunning for 1 h",
          color: "accent",
          live: true
        )
      ],
      closed: [],
      asked: "address",
      asks: asks(now),
      tour: [bar(now, 5, nil, "Tour, on the road", "Tour\nOn the road for 5 h", color: "info")],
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
  def handle_event("start", _params, socket), do: {:noreply, update(socket, :started, &(!&1))}

  def handle_event("open", %{"id" => id}, socket), do: {:noreply, assign(socket, asked: id)}

  def handle_event("fold", %{"id" => id}, socket) do
    fold = &if(id in &1, do: List.delete(&1, id), else: [id | &1])
    {:noreply, update(socket, :closed, fold)}
  end

  # The last answer brings all questions back.
  def handle_event("answer", %{"id" => id}, socket) do
    left = Enum.reject(socket.assigns.asks, &(&1.id == id))
    asks = if left == [], do: asks(socket.assigns.now), else: left
    {:noreply, assign(socket, asks: asks, asked: hd(asks).id)}
  end

  defp asks(now) do
    [
      %{
        id: "address",
        title: "Which address is right?",
        customer: "Bakery North",
        status: "waiting",
        short: "Two addresses",
        question:
          "The order says Mill Road 4, the customer says Mill Road 14. The parcel waits here.",
        answer: "Use Mill Road 14",
        bars: []
      },
      %{
        id: "cold",
        title: "Send the cheese on Friday?",
        customer: "School kitchen",
        status: "waiting",
        short: "May it wait for the cold truck?",
        question: "The cold truck is full today. The next one goes on Friday, two days late.",
        answer: "Send on Friday",
        bars: [
          bar(now, 20, nil, "Cheese, waits", "Cheese\nWaits for 20 h",
            color: "primary",
            variant: "outline"
          )
        ]
      },
      %{
        id: "flour",
        title: "Flour for hall B",
        customer: "Bakery South",
        status: "failed",
        short: "The truck broke down.",
        question: "The truck broke down on the way. Trying again sends another one.",
        answer: "Try again",
        bars: [
          bar(now, 50, 47, "Flour, failed", "Flour\nBroke down after 3 h",
            color: "danger",
            variant: "soft"
          )
        ]
      }
    ]
  end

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
