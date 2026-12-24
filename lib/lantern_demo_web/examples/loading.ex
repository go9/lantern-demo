defmodule LanternDemoWeb.Examples.Loading do
  @moduledoc false
  use LanternDemoWeb.Site.Example, stage: "row"

  example :button,
          "While the server works",
          "Show it only while the server works. This takes two seconds.",
          ~S"""
          <.button phx-click="export">Export</.button>
          <.loading :if={@exported == :busy} size="sm" label="Exporting" />
          <span role="status">{if @exported == :done, do: "57 orders exported."}</span>
          """

  example :variants, "Variants", "Pick one and use it everywhere.", ~S"""
  <.loading :for={variant <- ~w(ring dots)} variant={variant} />
  """

  example :sizes, "Sizes", "Small next to text, large on an empty page.", ~S"""
  <.loading :for={size <- ~w(xs sm md lg xl)} size={size} />
  """

  def init(socket), do: assign(socket, exported: nil)

  def handle_event("export", _params, socket) do
    Process.send_after(self(), "exported", 2000)
    {:noreply, assign(socket, exported: :busy)}
  end

  def handle_event("exported", _params, socket), do: {:noreply, assign(socket, exported: :done)}
end
