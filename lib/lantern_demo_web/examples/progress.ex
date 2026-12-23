defmodule LanternDemoWeb.Examples.Progress do
  @moduledoc false
  use LanternDemoWeb.Site.Example

  example :bar, "Bar", "The label is for screen readers. Show the number next to the bar.", ~S"""
  <div class="caption">Importing contacts <span>{@done}%</span></div>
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

  example :ring, "Ring", "For steps that are done, where there is little room.", ~S"""
  <div class="row">
    <.progress shape="ring" value={7} max={19} label="Tests done">7/19</.progress>
    <.progress shape="ring" value={19} max={19} label="Tests done" color="success">19</.progress>
  </div>
  """

  example :unknown, "Unknown length", "When you cannot say how long it takes.", ~S"""
  <.progress indeterminate label="Connecting" />
  """

  example :quota, "Quota", "Change the color before the limit is reached.", ~S"""
  <div class="caption">Storage <span>82 of 100 GB</span></div>
  <.progress label="Storage" value={82} color="warning" size="sm" />
  """

  def init(socket), do: assign(socket, done: 40)

  def handle_event("import", _params, socket),
    do: {:noreply, update(socket, :done, &min(&1 + 20, 100))}
end
