defmodule LanternDemoWeb.Examples.Loading do
  @moduledoc false
  use LanternDemoWeb.Site.Example, stage: "row"

  example :button,
          "In a button",
          "Show it only while the server works. This takes two seconds.",
          ~S"""
          <.button phx-click={JS.push("export", loading: "#export-busy")}>Export</.button>
          <span id="export-busy" class="busy"><.loading size="sm" label="Exporting" /></span>
          <span role="status">{@exported}</span>
          """

  example :variants, "Variants", "Pick one and use it everywhere.", ~S"""
  <.loading :for={variant <- ~w(ring dots-bounce dots-fade dots-scale)} variant={variant} />
  """

  example :sizes, "Sizes", "Small next to text, large on an empty page.", ~S"""
  <.loading :for={size <- ~w(xs sm md lg xl)} size={size} />
  """

  def init(socket), do: assign(socket, exported: nil)

  def handle_event("export", _params, socket) do
    Process.sleep(2000)
    {:noreply, assign(socket, exported: "57 orders exported.")}
  end
end
