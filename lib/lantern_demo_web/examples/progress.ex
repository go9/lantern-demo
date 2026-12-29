defmodule LanternDemoWeb.Examples.Progress do
  @moduledoc false
  use LanternDemoWeb.Site.Example

  example :bar, "Bar", "The label is for screen readers. Show the number next to the bar.", ~S"""
  <div style="display: flex; justify-content: space-between; margin-bottom: 8px">Importing contacts <span style="color: var(--lantern-fg-muted)">{@done}%</span></div>
  <.progress label="Importing contacts" value={@done} />
  <p><.button size="sm" phx-click="import" disabled={@done == 100}>Import more</.button></p>
  """

  example :parts,
          "Named parts",
          "When some of it failed. A part can be a link to what is in it.",
          ~S"""
          <.progress label="Import" max={120}>
            <:part label="Imported" value={84} color="success" />
            <:part label="Failed" value={4} color="danger" navigate="/components/table" />
            <:part label="Waiting" value={32} color="neutral" />
          </.progress>
          """

  example :several,
          "Several things in one bar",
          "Each part is as wide as its share and filled as far as it is done. Point at one, or press it.",
          ~S"""
          <.progress label="Folders" legend="none">
            <:part label="Photos" value={60} done={41} failed={6} on_click="open" />
            <:part label="Invoices" value={25} done={25} on_click="open" />
            <:part label="Notes" value={12} done={3} on_click="open" />
            <:part label="Old" value={3} done={0} on_click="open" />
          </.progress>
          <p>{@open || "Press a part"}</p>
          """

  example :steps, "A word under each", "For the few steps of one job.", ~S"""
  <.progress label="Order 1047, 2 of 4 steps done" legend="below" size="sm">
    <:part label="Pick" value={1} color="success" />
    <:part label="Pack" value={1} color="success" />
    <:part label="Ship" value={1} color="warning" />
    <:part label="Deliver" value={1} done={0} />
  </.progress>
  """

  example :skipped,
          "Passed over, and what waits",
          "A hollow part was skipped, which is not done. value_text says it in words.",
          ~S"""
          <.progress label="Order 1048" legend="below" size="sm">
            <:part label="Pick" value={1} color="success" value_text="done" />
            <:part label="No gift wrap" value={1} hollow value_text="skipped" />
            <:part label="Pay" value={1} color="primary" value_text="waits for you" />
            <:part label="Ship" value={1} done={0} value_text="not started" />
          </.progress>
          """

  example :marks,
          "In a line of text",
          "The same parts, small. The label says to screen readers how far it is.",
          ~S"""
          <p :for={{name, step} <- [{"Order 1046", 4}, {"Order 1047", 2}, {"Order 1048", 1}]} style="display: flex; align-items: center; gap: 10px; margin: 6px 0">
            {name}
            <.progress size="xs" label={"Step #{step} of 4"}>
              <:part
                :for={{part, i} <- Enum.with_index(~w(Pick Pack Ship Deliver), 1)}
                label={part}
                value={1}
                done={if i > step, do: 0, else: 1}
                color={if i == step, do: "info", else: "success"}
              />
            </.progress>
          </p>
          """

  example :ring, "Ring", "For steps that are done, where there is little room.", ~S"""
  <div style="display: flex; flex-wrap: wrap; align-items: center; gap: 10px">
    <.progress shape="ring" value={7} max={19} label="Tests done">7/19</.progress>
    <.progress shape="ring" value={19} max={19} label="Tests done" color="success">19</.progress>
  </div>
  """

  example :unknown, "Unknown length", "When you cannot say how long it takes.", ~S"""
  <.progress label="Connecting" />
  """

  example :quota, "Quota", "Change the color before the limit is reached.", ~S"""
  <div style="display: flex; justify-content: space-between; margin-bottom: 8px">Storage <span style="color: var(--lantern-fg-muted)">82 of 100 GB</span></div>
  <.progress label="Storage" value={82} max={100} color="warning" size="sm" />
  """

  def init(socket), do: assign(socket, done: 40, open: nil)

  def handle_event("open", %{"label" => label}, socket),
    do: {:noreply, assign(socket, open: label)}

  def handle_event("import", _params, socket),
    do: {:noreply, update(socket, :done, &min(&1 + 20, 100))}
end
