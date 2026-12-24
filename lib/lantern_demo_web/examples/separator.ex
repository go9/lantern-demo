defmodule LanternDemoWeb.Examples.Separator do
  @moduledoc false
  use LanternDemoWeb.Site.Example

  example :line, "Between groups", "Try space first. Add a line when space is not enough.", ~S"""
  <.stack>
    <span>Two-factor sign-in is on.</span>
    <.separator />
    <span>Last sign-in: today, 09:15.</span>
  </.stack>
  """

  example :text, "With a word", "For a choice between two ways.", ~S"""
  <.stack>
    <.button phx-click="passkey">Sign in with a passkey</.button>
    <.separator text="or" />
    <.button phx-click="email-link">Email me a link</.button>
  </.stack>
  """

  example :vertical, "Vertical", "Between items on one line.", ~S"""
  <div style="display: flex; flex-wrap: wrap; align-items: center; gap: 10px">
    <span>Website</span>
    <.separator vertical />
    <span>12 open tickets</span>
  </div>
  """
end
