defmodule LanternDemoWeb.Examples.StatusDot do
  @moduledoc false
  use LanternDemoWeb.Site.Example, stage: "row"

  example :words, "With a word", "The word says the same as the color.", ~S"""
  <.status_dot color="success">Running</.status_dot>
  <.status_dot color="warning">Slow</.status_dot>
  <.status_dot color="danger">Down</.status_dot>
  <.status_dot>Off</.status_dot>
  """

  example :pulse,
          "Going on now",
          "It turns grey when the page loses its connection, because then nobody knows.",
          ~S"""
          <.status_dot color="info" pulse>Deploying</.status_dot>
          """

  example :alone, "Without a word", "Then it needs a label for screen readers.", ~S"""
  <span><.status_dot color="danger" label="Offline" /> web-1</span>
  """

  example :icon,
          "An icon and a line",
          "When the kind of thing matters as much as its state.",
          ~S"""
          <.status_dot icon="square-2-stack" color="success" description="Made from production">Copy</.status_dot>
          <.status_dot icon="user" color="warning" description="With production">Shared</.status_dot>
          """

  @accessibility [
    "Color is never the only sign: there is a word, or a label that a screen reader says."
  ]
end
