defmodule LanternDemoWeb.Examples.Tooltip do
  @moduledoc false
  use LanternDemoWeb.Site.Example, stage: "row"

  example :hint,
          "A hint",
          "Shows when people point at the control or move the focus to it.",
          ~S"""
          <.tooltip id="copy-hint" value="Copies the invite link">
            <.button phx-click="copy-link">Copy link</.button>
          </.tooltip>
          """

  example :sides, "Sides", "Pick the side where nothing important is covered.", ~S"""
  <.tooltip
    :for={side <- ~w(top right bottom left)}
    id={"tip-#{side}"}
    value={"On the #{side}"}
    placement={side}
  >
    <.button phx-click={side}>{side}</.button>
  </.tooltip>
  """

  example :disabled,
          "Why it is disabled",
          "A disabled button takes no focus, so the tooltip does.",
          ~S"""
          <.tooltip id="publish-hint" value="Only admins can publish">
            <.button disabled>Publish</.button>
          </.tooltip>
          """

  example :content, "With a shortcut", "Use the content slot for more than text.", ~S"""
  <.tooltip id="search-hint">
    <.button phx-click={LanternUI.open_dialog("search")}>Search</.button>
    <:content>Search <.kbd keys={[:command, "K"]} size="xs" /></:content>
  </.tooltip>
  """

  @accessibility [
    "A phone has no pointer to hover with. Never put something in a tooltip that people need.",
    "An icon button with a label already has a tooltip."
  ]
end
