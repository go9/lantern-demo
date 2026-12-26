defmodule LanternDemoWeb.Examples.Radio do
  @moduledoc false
  use LanternDemoWeb.Site.Example, stage: "narrow"

  example :list, "List", "Use it for two to five options that people should compare.", ~S"""
  <form id="billing-form" phx-change="billing">
    <.radio id="billing" name="billing" label="Billing" value={@billing}>
      <:radio value="monthly" label="Monthly" description="$12 per seat" />
      <:radio value="yearly" label="Yearly" description="$10 per seat" />
    </.radio>
  </form>
  <p>10 seats cost {if @billing == "monthly", do: "$120", else: "$100"} per month.</p>
  """

  example :cards,
          "Cards",
          "The whole card is the target. Good when each option needs a line of text.",
          ~S"""
          <.radio id="plan-cards" name="plan" label="Plan" value="team" variant="cards">
            <:radio value="free" label="Free" description="One project" />
            <:radio value="team" label="Team" description="Unlimited projects" />
            <:radio
              value="business"
              label="Business"
              sublabel="Ask us"
              description="Single sign-on"
              disabled
            />
          </.radio>
          """

  example :error, "Error", "Leave the value empty to make people choose.", ~S"""
  <.radio id="reason" name="reason" label="Reason for the refund" errors={["choose one"]}>
    <:radio value="damaged" label="Arrived damaged" />
    <:radio value="late" label="Came too late" />
  </.radio>
  """

  example :segmented, "Segmented", "For short words side by side, in a form.", ~S"""
  <.radio id="unit" name="unit" label="Weight in" value="kg" variant="segmented">
    <:radio value="kg" label="Kilograms" />
    <:radio value="lb" label="Pounds" />
  </.radio>
  """

  example :pictures, "Pictures", "For a choice that people know when they see it.", ~S"""
  <.radio id="start" name="start" label="Start page" value="inbox" variant="pictures">
    <:radio value="inbox" label="Inbox"><img src="/pictures/app-inbox.svg" alt="" /></:radio>
    <:radio value="invoices" label="Invoices"><img src="/pictures/app-invoice.svg" alt="" /></:radio>
    <:radio value="report" label="Report"><img src="/pictures/app-report.svg" alt="" /></:radio>
  </.radio>
  """

  @keyboard [
    {["Tab"], "Move to the chosen option."},
    {["↓"], "Choose the next option."},
    {["↑"], "Choose the previous option."}
  ]

  def init(socket), do: assign(socket, billing: "yearly")

  def handle_event("billing", %{"billing" => billing}, socket),
    do: {:noreply, assign(socket, billing: billing)}
end
