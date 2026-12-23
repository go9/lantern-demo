defmodule LanternDemoWeb.Examples.Checkbox do
  @moduledoc false
  use LanternDemoWeb.Site.Example, stage: "narrow"

  example :single, "One option", "Off sends false, so the server always gets an answer.", ~S"""
  <form id="terms-form" phx-change="report">
    <.checkbox
      id="report"
      name="report"
      label="Send a weekly report"
      description={if @report, do: "Next one on Monday.", else: "You get no report."}
      checked={@report}
    />
  </form>
  """

  example :list,
          "Several in a list",
          "Put them in a form_group with a legend that asks the question.",
          ~S"""
          <form id="days-form" phx-change="days">
            <.form_group legend="Open on">
              <.checkbox
                :for={day <- ~w(Monday Tuesday Wednesday)}
                id={"day-#{day}"}
                name={"days[#{day}]"}
                label={day}
                checked={day in @days}
              />
            </.form_group>
          </form>
          <p>{length(@days)} of 3 days</p>
          """

  example :some,
          "Some of a list",
          "A dash says that some are on. One click turns all of them on.",
          ~S"""
          <form id="access-form" phx-change="access">
            <.stack gap="sm">
              <.checkbox
                id="access-all"
                name="all"
                label="All projects"
                checked={length(@access) == 3}
                indeterminate={length(@access) in 1..2}
              />
              <.checkbox
                :for={project <- ~w(Website Shop Intranet)}
                id={"access-#{project}"}
                name={"access[#{project}]"}
                label={project}
                checked={project in @access}
              />
            </.stack>
          </form>
          """

  example :states, "Error and disabled", "Say what is wrong next to the box.", ~S"""
  <.stack gap="sm">
    <.checkbox id="agree" name="agree" label="I agree to the terms" errors={["must be accepted"]} />
    <.checkbox id="sso" name="sso" label="Single sign-on" sublabel="Business plan" disabled />
  </.stack>
  """

  example :group, "One field, several values", "The form gets a list of what is on.", ~S"""
  <form id="scopes-form" phx-change="scopes">
    <.checkbox_group id="scopes" name="scopes" label="What the key may do" value={@scopes}>
      <:checkbox value="read" label="Read" description="See orders and customers." />
      <:checkbox value="write" label="Write" description="Change orders." />
      <:checkbox value="admin" label="Admin" description="Only for owners." disabled />
    </.checkbox_group>
  </form>
  <p>{if @scopes == [], do: "Nothing yet", else: Enum.join(@scopes, ", ")}</p>
  """

  @keyboard [{["Space"], "Turn the box on or off."}]

  def init(socket),
    do: assign(socket, scopes: ["read"], report: true, days: ["Monday"], access: ["Shop"])

  def handle_event("scopes", params, socket),
    do: {:noreply, assign(socket, scopes: Enum.reject(params["scopes"] || [], &(&1 == "")))}

  def handle_event("report", %{"report" => on}, socket),
    do: {:noreply, assign(socket, report: on == "true")}

  def handle_event("access", %{"_target" => ["all"], "all" => all}, socket),
    do:
      {:noreply,
       assign(socket, access: if(all == "true", do: ~w(Website Shop Intranet), else: []))}

  def handle_event("access", %{"access" => access}, socket),
    do: {:noreply, assign(socket, access: for({project, "true"} <- access, do: project))}

  def handle_event("days", %{"days" => days}, socket),
    do: {:noreply, assign(socket, days: for({day, "true"} <- days, do: day))}
end
