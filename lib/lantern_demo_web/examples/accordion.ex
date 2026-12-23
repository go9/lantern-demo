defmodule LanternDemoWeb.Examples.Accordion do
  @moduledoc false
  use LanternDemoWeb.Site.Example

  example :faq, "Questions", "One is open at a time.", ~S"""
  <.accordion id="faq">
    <.accordion_item id="faq-plans" expanded>
      <:header>Can I change plans later?</:header>
      <:panel>Yes. The price changes from the next invoice.</:panel>
    </.accordion_item>
    <.accordion_item id="faq-cancel">
      <:header>What happens when I cancel?</:header>
      <:panel>You keep access until the period you paid for ends.</:panel>
    </.accordion_item>
  </.accordion>
  """

  example :multiple, "Several open", "Let people compare sections.", ~S"""
  <.accordion id="release-notes" multiple>
    <.accordion_item id="notes-new" expanded>
      <:header>New</:header>
      <:panel>Export orders to CSV.</:panel>
    </.accordion_item>
    <.accordion_item id="notes-fixed" expanded>
      <:header>Fixed</:header>
      <:panel>Refunds no longer time out.</:panel>
    </.accordion_item>
  </.accordion>
  """

  example :server,
          "The server decides",
          "With controlled, the server holds the list of open sections.",
          ~S"""
          <.accordion id="checkout" controlled value={["checkout-#{@step}"]} on_change="ignore">
            <.accordion_item id="checkout-address">
              <:header>1. Address</:header>
              <:panel><.button size="sm" phx-click="step" phx-value-to="payment">Use this address</.button></:panel>
            </.accordion_item>
            <.accordion_item id="checkout-payment">
              <:header>2. Payment</:header>
              <:panel><.button size="sm" phx-click="step" phx-value-to="address">Back to the address</.button></:panel>
            </.accordion_item>
          </.accordion>
          """

  @keyboard [
    {["Enter"], "Open or close the section."},
    {["↓"], "Go to the next heading."},
    {["Home"], "Go to the first heading."}
  ]

  def init(socket), do: assign(socket, step: "address")
  def handle_event("step", %{"to" => step}, socket), do: {:noreply, assign(socket, step: step)}

  def handle_event("ignore", _params, socket),
    do: {:noreply, LanternUI.send_toast(socket, :info, "Finish this step first.")}
end
