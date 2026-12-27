defmodule LanternDemoWeb.Examples.FlowCanvas do
  @moduledoc false
  use LanternDemoWeb.Site.Example

  example :connect,
          "Connect services",
          "Drag from the dot of a box to another box. The ones that take it light up. Let go on the empty canvas to add a new one. Press a line to remove it.",
          ~S"""
          <.flow_canvas
            id="services"
            direction="down"
            label="Services and what they use"
            nodes={@nodes}
            edges={@edges}
            selected={@selected}
            on_select="select"
            on_connect="connect"
            on_connect_empty="new-from"
            on_disconnect="disconnect"
          >
            <:node :let={node}>
              <span style="display: flex; align-items: center; gap: 6px; font-weight: 600"><.icon name={node.icon} /> {node.label}</span>
              <small>{node.kind}</small>
            </:node>
          </.flow_canvas>

          <.modal id="join" aria_labelledby="join-title">
            <form :if={@join} id="join-form" phx-submit="join">
              <.stack>
                <h3 id="join-title">Connect {@join.source} to {@join.target}</h3>
                <.input id="join-name" name="name" label="Name" value={@join.name} errors={@errors} autofocus />
                <.form_actions>
                  <.button type="button" phx-click={LanternUI.close("join")}>Cancel</.button>
                  <.button variant="solid">Connect</.button>
                </.form_actions>
              </.stack>
            </form>
          </.modal>
          """

  example :columns,
          "Names above the columns",
          "Give each box the name of its column. It then stands there, wherever its lines go.",
          ~S"""
          <.flow_canvas
            id="columns"
            label="What each repository runs"
            nodes={[
              %{id: "shop", label: "shop", column: "Repositories"},
              %{id: "docs", label: "docs", column: "Repositories"},
              %{id: "web", label: "Web", column: "Apps"},
              %{id: "worker", label: "Worker", column: "Apps"},
              %{id: "orders", label: "orders", column: "Databases"},
              %{id: "search", label: "search", column: "Databases", muted: true}
            ]}
            edges={[
              %{source: "shop", target: "web"},
              %{source: "shop", target: "worker"},
              %{source: "web", target: "orders"},
              %{source: "worker", target: "orders"}
            ]}
          />
          """

  example :lines,
          "Lines",
          "Solid, dashed, or live for work that is going on. A line may go back, or to its own box.",
          ~S"""
          <.flow_canvas
            id="release"
            label="How a release goes out"
            nodes={[
              %{id: "build", label: "Build", width: 140},
              %{id: "test", label: "Test", width: 140},
              %{id: "review", label: "Review", width: 140},
              %{id: "deploy", label: "Deploy", width: 140}
            ]}
            edges={[
              %{source: "build", target: "test", line: "live", label: "running"},
              %{source: "test", target: "test", line: "dashed", label: "retry"},
              %{source: "test", target: "review"},
              %{source: "review", target: "deploy"},
              %{source: "review", target: "build", line: "dashed", label: "changes"}
            ]}
          />
          """

  example :places,
          "Places that stay",
          "Move a box and load the page again. With storage_key the browser remembers, and with on_move your server can.",
          ~S"""
          <.flow_canvas
            id="rooms"
            direction="down"
            label="Rooms and their sensors"
            storage_key="demo-rooms"
            nodes={[
              %{id: "hub", label: "Hub"},
              %{id: "kitchen", label: "Kitchen"},
              %{id: "hall", label: "Hall"},
              %{id: "garden", label: "Garden"}
            ]}
            edges={[
              %{source: "hub", target: "kitchen"},
              %{source: "hub", target: "hall"},
              %{source: "hall", target: "garden"}
            ]}
          />
          """

  example :planned,
          "Heads, and boxes that are not there yet",
          "A title is the head of a box. A muted box is quiet and dashed. The canvas is as high as its boxes need.",
          ~S"""
          <.flow_canvas
            id="shop"
            label="The shop and what it needs"
            readonly
            nodes={[
              %{id: "shop", label: "Shop", text: "Open since May", height: 84},
              %{id: "stock", label: "Stock room", text: "Hall B", height: 84},
              %{id: "cafe", label: "Café", text: "Opens in spring", height: 84, muted: true}
            ]}
            edges={[
              %{source: "shop", target: "stock"},
              %{source: "shop", target: "cafe", line: "dashed"}
            ]}
          >
            <:title :let={node}>{node.label}</:title>
            <:node :let={node}><small>{node.text}</small></:node>
          </.flow_canvas>
          """

  example :large,
          "Larger than the screen",
          "On a wide screen it never starts smaller than you can read, and start_at names the boxes to begin with. A phone shows them all first. With readonly nobody moves or joins them.",
          ~S"""
          <.flow_canvas
            id="packages"
            label="Packages and what they need"
            nodes={@packages}
            edges={@needs}
            start_at={["phoenix"]}
            readonly
          />
          """

  @keyboard [
    {["Tab"], "Go through the boxes and their handles."},
    {["Enter"], "On a box, select it. On a handle, start a line, and Enter on a box connects."},
    {["↑"], "Move the box, or pan when the canvas has the focus. With Shift it goes further."},
    {["+"], "Zoom in, and - zooms out. Ctrl or ⌘ with the wheel does both."},
    {["0"], "Show everything."},
    {["Delete"], "Remove the selected line. Tab reaches the lines after the zoom buttons."},
    {["Esc"], "Stop the line, or clear the selection."}
  ]

  @accessibility [
    "A screen reader hears each step of a new line, and finds all lines in a list called Connections.",
    "On a phone, tap a handle and then a box, or drag. Hold a box to move it. A swipe up or down scrolls the page."
  ]

  @kinds %{
    "repository" => %{icon: "folder", output: "repository"},
    "app" => %{icon: "window", output: "app", accepts: ["repository"]},
    "database" => %{icon: "circle-stack", accepts: ["app"]}
  }

  def init(socket) do
    needs = needs()

    assign(socket,
      nodes: [
        service("storefront", "repository"),
        service("jobs", "repository"),
        service("web", "app"),
        service("worker", "app"),
        service("orders", "database"),
        service("search", "database")
      ],
      edges: [
        %{source: "storefront", target: "web", label: "deploys", line: "live"},
        %{source: "jobs", target: "worker", label: "deploys"},
        %{source: "web", target: "orders", label: "DATABASE_URL"},
        %{source: "worker", target: "search", label: "SEARCH_URL"}
      ],
      selected: nil,
      join: nil,
      errors: [],
      needs: needs,
      packages:
        for(
          id <- needs |> Enum.flat_map(&[&1.source, &1.target]) |> Enum.uniq(),
          do: %{id: id, label: id, width: 160, height: 44}
        )
    )
  end

  def handle_event("select", %{"id" => id}, socket), do: {:noreply, assign(socket, selected: id)}

  def handle_event("connect", %{"source" => source, "target" => target}, socket),
    do: {:noreply, ask(socket, source, target)}

  def handle_event("new-from", %{"source" => source, "x" => x, "y" => y}, socket) do
    kind = if kind(socket, source) == "repository", do: "app", else: "database"
    name = "#{kind}-#{length(socket.assigns.nodes) + 1}"
    node = Map.merge(service(name, kind), %{x: x, y: y})
    {:noreply, socket |> update(:nodes, &(&1 ++ [node])) |> ask(source, name)}
  end

  def handle_event("join", %{"name" => name}, %{assigns: %{join: %{} = join}} = socket) do
    case String.trim(name) do
      "" ->
        {:noreply, assign(socket, errors: ["can't be blank"])}

      name ->
        edge = %{source: join.source, target: join.target, label: String.slice(name, 0, 40)}

        {:noreply, socket |> update(:edges, &(&1 ++ [edge])) |> LanternUI.close("join")}
    end
  end

  def handle_event("disconnect", %{"source" => source, "target" => target}, socket) do
    gone = &(&1.source == source and &1.target == target)
    {:noreply, update(socket, :edges, &Enum.reject(&1, gone))}
  end

  defp ask(socket, source, target) do
    name = if kind(socket, source) == "repository", do: "deploys", else: "DATABASE_URL"

    socket
    |> assign(join: %{source: source, target: target, name: name}, errors: [])
    |> LanternUI.open("join")
  end

  defp kind(socket, id), do: Enum.find_value(socket.assigns.nodes, &(&1.id == id && &1.kind))

  defp service(name, kind),
    do: Map.merge(@kinds[kind], %{id: name, label: name, kind: kind})

  defp needs do
    for {source, targets} <- [
          {"phoenix", ~w(plug phoenix_pubsub phoenix_template websock_adapter)},
          {"phoenix_live_view", ~w(phoenix phoenix_html telemetry)},
          {"phoenix_template", ~w(phoenix_html)},
          {"websock_adapter", ~w(websock bandit)},
          {"bandit", ~w(thousand_island plug hpax)},
          {"plug", ~w(mime plug_crypto telemetry)},
          {"ecto_sql", ~w(ecto db_connection postgrex)},
          {"ecto", ~w(decimal telemetry)},
          {"postgrex", ~w(db_connection decimal)},
          {"phoenix_ecto", ~w(ecto phoenix_html plug)}
        ],
        target <- targets,
        do: %{source: source, target: target}
  end
end
