defmodule LanternDemoWeb.Examples.Agent.DiffTable do
  @moduledoc false
  use LanternDemoWeb.Site.Example

  @flavors [
    %{
      id: "rocky",
      name: "Rocky Road",
      category: "Classic",
      color: "accent",
      supplier: "aurora-scoops"
    },
    %{
      id: "gum",
      name: "Bubblegum",
      category: "Retro",
      color: "neutral",
      supplier: "kumo-creamery"
    },
    %{
      id: "mint",
      name: "Mint Chip",
      category: "Classic",
      color: "accent",
      supplier: "maple-orbit"
    }
  ]
  @added %{
    id: "nut",
    name: "Pistachio",
    category: "Seasonal",
    color: "success",
    supplier: "maple-orbit",
    change: "added"
  }

  example :proposal,
          "A proposal",
          "The person takes changes out or back in, then applies them.",
          ~S"""
          <.diff_table
            id="proposal"
            title="Proposed menu cleanup"
            hint={if !@proposal.applied, do: "Click changed rows to toggle"}
            rows={@proposal.rows}
            excluded={@proposal.excluded}
            on_toggle="toggle"
            applied={@proposal.applied}
            style="max-width: 380px"
          >
            <:col :let={row} label="Flavor" width="34%">{row.name}</:col>
            <:col :let={row} label="Category" width="28%">
              <.pill dot color={row.color}>{row.category}</.pill>
            </:col>
            <:col :let={row} label="Supplier" width="38%">{row.supplier}</:col>
            <:actions>
              <.button
                size="sm"
                variant="solid"
                color="accent"
                class="lui-agent-btn"
                disabled={changes(@proposal) == 0}
                phx-click="apply"
              >
                Apply {changes(@proposal)} changes
              </.button>
            </:actions>
          </.diff_table>
          """

  script(:proposal, [
    {0, rows: @flavors, excluded: [], applied: false},
    {180, rows: removed()},
    {260, rows: removed() ++ [@added]}
  ])

  example :decision, "One decision", "Without on_toggle the change is taken as a whole.", ~S"""
  <.diff_table id="decision" title="Changes against main" rows={@files}>
    <:col :let={file} label="File" width="75%">{file.path}</:col>
    <:col :let={file} label="Lines">+{file.added} −{file.removed}</:col>
    <:summary>3 files</:summary>
    <:actions>
      <.button size="sm" variant="ghost" class="lui-agent-btn" phx-click="reject">Reject</.button>
      <.button size="sm" variant="solid" class="lui-agent-btn" phx-click="approve">Approve</.button>
    </:actions>
  </.diff_table>
  """

  example :fields, "Fields in the cells", "Rows can come and go while someone types.", ~S"""
  <form id="tickets" phx-change="edit" phx-submit="create">
    <.diff_table id="draft" title="Draft plan" hint={"#{length(@tickets)} tickets"} rows={@tickets}>
      <:col :let={ticket} label="Ticket" width="44%">
        <.input id={"title-#{ticket.id}"} name={"title[#{ticket.id}]"} value={ticket.title} label={"Title of #{ticket.id}"} />
      </:col>
      <:col :let={ticket} label="Risk" width="34%">
        <.select
          id={"risk-#{ticket.id}"}
          name={"risk[#{ticket.id}]"}
          value={ticket.risk}
          options={["low", "medium", "high"]}
          label={"Risk of #{ticket.id}"}
        />
      </:col>
      <:col :let={ticket} label="Remove">
        <.button
          type="button"
          size="icon-xs"
          variant="ghost"
          aria-label={"Remove #{ticket.title}"}
          phx-click="remove"
          phx-value-id={ticket.id}
        >
          <.icon name="x-mark" />
        </.button>
      </:col>
      <:actions>
        <.button type="button" size="sm" variant="ghost" class="lui-agent-btn" phx-click="add">Add a ticket</.button>
        <.button type="submit" size="sm" variant="solid" class="lui-agent-btn">Create</.button>
      </:actions>
    </.diff_table>
  </form>
  """

  @keyboard [
    {["Tab"], "Goes to the next changed row, then to the buttons."},
    {["Space"], "Takes the change out or back in."}
  ]
  @accessibility [
    "Screen readers hear Added or Removed before the name of the row.",
    "A changed row is a checkbox with that name. When the changes are applied, they hear how many."
  ]

  def init(socket) do
    assign(socket,
      files: [
        %{id: 1, path: "lib/shop/menu.ex", added: 41, removed: 12},
        %{id: 2, path: "lib/shop/season.ex", added: 88, removed: 0, change: "added"},
        %{id: 3, path: "lib/shop/retro.ex", added: 0, removed: 120, change: "removed"}
      ],
      tickets: [
        %{id: "T-1", title: "Read the supplier list", risk: "low"},
        %{id: "T-2", title: "Order waffle cones", risk: "medium", change: "added"}
      ]
    )
  end

  def handle_event("toggle", %{"id" => id}, socket) do
    excluded = socket.assigns.proposal.excluded
    excluded = if id in excluded, do: excluded -- [id], else: [id | excluded]
    {:noreply, play(socket, :proposal, [{0, excluded: excluded}])}
  end

  def handle_event("apply", _params, socket),
    do: {:noreply, play(socket, :proposal, [{0, applied: true}])}

  def handle_event("add", _params, socket) do
    id = "T-#{System.unique_integer([:positive])}"
    ticket = %{id: id, title: "New ticket", risk: "low", change: "added"}
    {:noreply, update(socket, :tickets, &(&1 ++ [ticket]))}
  end

  def handle_event("remove", %{"id" => id}, socket),
    do: {:noreply, update(socket, :tickets, fn all -> Enum.reject(all, &(&1.id == id)) end)}

  def handle_event("edit", params, socket) do
    tickets =
      for ticket <- socket.assigns.tickets do
        %{ticket | title: params["title"][ticket.id], risk: params["risk"][ticket.id]}
      end

    {:noreply, assign(socket, tickets: tickets)}
  end

  def changes(proposal),
    do: Enum.count(proposal.rows, &(&1[:change] && &1.id not in proposal.excluded))

  defp removed do
    for row <- @flavors, do: if(row.id == "mint", do: row, else: Map.put(row, :change, "removed"))
  end
end
