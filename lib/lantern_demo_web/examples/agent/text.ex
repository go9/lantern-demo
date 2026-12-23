defmodule LanternDemoWeb.Examples.Agent.Text do
  @moduledoc false
  use LanternDemoWeb.Site.Example

  example :shimmer, "Shimmer", "A label for as long as something goes on.", ~S"""
  <.shimmer>Checking the address…</.shimmer>
  """

  example :names, "Names", "People, companies and records inside a sentence.", ~S"""
  Order from <.entity_chip name="Cedar Farms" color="success" /> before
  <.entity_chip name="Polar Express" color="accent" /> runs out.
  """

  example :values, "Values", "The color says how good or bad a value is.", ~S"""
  Lead time is <.pill color="success">7 days</.pill>, the price went up <.pill color="danger">18%</.pill>
  and the minimum is <.pill>40 cases</.pill>.
  """

  example :status, "Status", "With a dot it stands on its own.", ~S"""
  <div style="display: flex; flex-wrap: wrap; align-items: center; gap: 10px">
    <.pill dot>Draft</.pill>
    <.pill dot color="accent">Running</.pill>
    <.pill dot color="success">Done</.pill>
    <.pill dot color="warning">Needs review</.pill>
    <.pill dot color="danger">Failed</.pill>
  </div>
  """

  @accessibility [
    "Say it in the text too. Screen readers do not hear the color.",
    "The first letter in a name chip is hidden from them."
  ]
end
