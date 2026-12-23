defmodule LanternDemoWeb.Examples.Icon do
  @moduledoc false
  use LanternDemoWeb.Site.Example, stage: "row"

  example :text, "Next to text", "It takes the size and the color of the text around it.", ~S"""
  <span><.icon name="clock" /> Deployed 2 minutes ago</span>
  <strong style="font-size: 20px"><.icon name="folder" /> Website</strong>
  """

  example :button, "In a button", "Without text, the button needs a label.", ~S"""
  <.button phx-click="print"><.icon name="printer" /> Print</.button>
  <.button size="icon" label="Delete" phx-click="delete"><.icon name="trash" /></.button>
  """

  example :all,
          "All icons",
          "These come with Lantern. Your own heroicons classes work too.",
          ~S"""
          <span :for={name <- @names} style="display: flex; align-items: center; gap: 8px; width: 170px"><.icon name={name} /> {name}</span>
          """

  @accessibility [
    "An icon is hidden from screen readers. Put the meaning in the text or in the button's label."
  ]

  def init(socket) do
    %{attrs: attrs} = LanternUI.Components.Icon.__components__().icon
    assign(socket, names: Enum.find(attrs, &(&1.name == :name)).opts[:values])
  end
end
