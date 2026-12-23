defmodule LanternDemoWeb.Examples.HostBadge do
  @moduledoc false
  use LanternDemoWeb.Site.Example

  example :list, "In a list", "Where each app runs.", ~S"""
  <.list_row title="Website" description="website.example.com">
    <:trailing><.host_badge host="Fly" /></:trailing>
  </.list_row>
  <.list_row title="Orders database" description="Postgres 18">
    <:trailing><.host_badge host="Neon" /></:trailing>
  </.list_row>
  """

  example :choice,
          "Not available yet",
          "The badge only says it. Turn the option itself off.",
          ~S"""
          <.radio name="host" label="Run it on" value="fly">
            <:radio value="fly"><.host_badge host="Fly" /></:radio>
            <:radio value="render" disabled><.host_badge host="Render" coming_soon /></:radio>
          </.radio>
          """

  example :plain, "The badge", "Any name will do.", ~S"""
  <div style="display: flex; flex-wrap: wrap; align-items: center; gap: 10px">
    <.host_badge host="Our own server" />
    <.host_badge host="Hetzner" coming_soon />
  </div>
  """

  @accessibility ["It is plain text, so a screen reader reads it and Tab passes it."]
end
