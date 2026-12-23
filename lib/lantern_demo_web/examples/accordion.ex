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
          "The server opens the next one",
          "Give value. People still open and close sections, and your next change wins.",
          ~S"""
          <.accordion id="checkout" value={@open} on_change="toggle">
            <.accordion_item id="checkout-address" expanded={"checkout-address" in @open}>
              <:header>1. Address</:header>
              <:panel>
                <.button size="sm" phx-click="step" phx-value-section="payment">Use this address</.button>
              </:panel>
            </.accordion_item>
            <.accordion_item id="checkout-payment" expanded={"checkout-payment" in @open}>
              <:header>2. Payment</:header>
              <:panel>
                <.button size="sm" phx-click="step" phx-value-section="address">Back to the address</.button>
              </:panel>
            </.accordion_item>
          </.accordion>
          """

  @keyboard [
    {["Enter"], "Open or close the section."},
    {["↓"], "Go to the next heading."},
    {["↑"], "Go to the previous heading."},
    {["Home"], "Go to the first heading."},
    {["End"], "Go to the last heading."}
  ]

  def init(socket), do: assign(socket, open: ["checkout-address"])

  def handle_event("step", %{"section" => section}, socket),
    do: {:noreply, assign(socket, open: ["checkout-#{section}"])}

  def handle_event("toggle", %{"value" => open}, socket),
    do: {:noreply, assign(socket, open: open)}
end
