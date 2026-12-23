defmodule LanternDemoWeb.Examples.ToggleGroup do
  @moduledoc false
  use LanternDemoWeb.Site.Example, stage: "narrow"

  example :days, "In a form", "Any number can be on. The server gets the list.", ~S"""
  <form id="hours-form" phx-change="days">
    <.toggle_group
      name="days"
      value={@days}
      label="Open on"
      help_text={"#{length(@days)} of 7 days"}
    >
      <:toggle :for={day <- ~w(Mon Tue Wed Thu Fri Sat Sun)} value={day}>{day}</:toggle>
    </.toggle_group>
  </form>
  """

  example :icons, "With icons", "Keep the word: an icon alone makes people guess.", ~S"""
  <.toggle_group name="channels" value={["email"]} label="Notify by" size="sm">
    <:toggle value="email"><.icon name="inbox" /> Email</:toggle>
    <:toggle value="browser"><.icon name="window" /> Browser</:toggle>
    <:toggle value="print"><.icon name="printer" /> Print</:toggle>
  </.toggle_group>
  """

  example :states, "Error and disabled", "One can be off for good, or all of them.", ~S"""
  <.stack gap="lg">
    <.toggle_group name="region" label="Ship to" errors={["Choose one or more regions."]}>
      <:toggle value="eu">Europe</:toggle>
      <:toggle value="asia">Asia</:toggle>
      <:toggle value="moon" disabled>Moon</:toggle>
    </.toggle_group>
    <.toggle_group name="plan" label="Add-ons" value={["sso"]} disabled>
      <:toggle value="sso">Single sign-on</:toggle>
      <:toggle value="audit">Audit log</:toggle>
    </.toggle_group>
  </.stack>
  """

  @keyboard [
    {["Tab"], "Go to the next button."},
    {["Space"], "Turn it on or off."}
  ]
  @accessibility ["They are checkboxes in a named group, and a screen reader says so."]

  def init(socket), do: assign(socket, days: ~w(Mon Tue))

  def handle_event("days", params, socket),
    do: {:noreply, assign(socket, days: Enum.reject(params["days"], &(&1 == "")))}
end
