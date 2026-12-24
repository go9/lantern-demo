defmodule LanternDemoWeb.Examples.Input do
  @moduledoc false
  use LanternDemoWeb.Site.Example, stage: "narrow"

  example :form,
          "In a form",
          "Give it a form field. It takes the name, the value and the errors from there.",
          ~S"""
          <.form for={@form} id="invite" phx-change="check" phx-submit="invite">
            <.stack>
              <.input field={@form[:name]} label="Name" />
              <.input field={@form[:email]} type="email" label="Email" help_text="We send the invite here." />
              <.input field={@form[:admin]} type="checkbox" label="Make them an admin" />
              <div><.button type="submit" variant="solid">Send invite</.button></div>
            </.stack>
          </.form>
          """

  example :affixes, "Before and after", "Units, icons and fixed parts of a value.", ~S"""
  <.stack>
    <.input id="price" name="price" label="Price" value="29.00" inputmode="decimal">
      <:inner_prefix>$</:inner_prefix>
      <:inner_suffix>per seat</:inner_suffix>
    </.input>
    <.input id="subdomain" name="subdomain" label="Address" value="acme">
      <:outer_prefix>https://</:outer_prefix>
      <:outer_suffix>.example.com</:outer_suffix>
    </.input>
  </.stack>
  """

  example :states,
          "Error and disabled",
          "An error replaces the help text and is announced with the field.",
          ~S"""
          <.stack>
            <.input
              id="handle"
              name="handle"
              label="Handle"
              value="priya shah"
              errors={["cannot contain a space"]}
            />
            <.input
              id="plan"
              name="plan"
              label="Plan"
              value="Team"
              help_text="Ask an owner to change it."
              disabled
            />
          </.stack>
          """

  example :money,
          "Money",
          "The amount is grouped while people type. With submit=\"raw\" the server gets a plain number.",
          ~S"""
          <form id="budget-form" phx-change="budget">
            <.input name="budget" type="money" label="Monthly budget" value={@budget} submit="raw" />
          </form>
          <p>The server has {inspect(@budget)}.</p>
          """

  example :code,
          "A code",
          "One field with six boxes, so pasting works and a phone suggests the code. The last digit sends the form. The right one is 482 913.",
          ~S"""
          <.form for={@login} id="verify-form" phx-submit="verify">
            <.stack>
              <.input
                field={@login[:code]}
                type="code"
                label="Code"
                help_text="Open your authenticator app."
              />
              <.button variant="solid" saved={@verified}>Verify</.button>
            </.stack>
          </.form>
          """

  example :group,
          "Groups and actions",
          "A legend for fields that belong together, and one row for the buttons.",
          ~S"""
          <.stack>
            <.form_group legend="Billing address">
              <.input id="street" name="street" label="Street" />
              <.input id="city" name="city" label="City" />
            </.form_group>
            <.form_actions>
              <.button variant="ghost" phx-click="cancel">Cancel</.button>
              <.button variant="solid" phx-click="save-address">Save address</.button>
            </.form_actions>
          </.stack>
          """

  example :suggestions,
          "Suggestions",
          "The browser shows them while people type. They can write something else too.",
          ~S"""
          <.input
            id="pickup"
            name="city"
            label="Pick up in"
            suggestions={["Amsterdam", "Barcelona", "Berlin", "Lisbon"]}
          />
          """

  @accessibility [
    "The label, the help text and the error are tied to the field, so a screen reader reads them together.",
    "A code is one field for a screen reader too. After a wrong one the focus is in it, and the next digit starts again.",
    "A placeholder is not a label. Always set label, or aria-label where there is no room."
  ]

  def init(socket),
    do:
      assign(socket,
        form: invite_form(%{"name" => "", "email" => ""}),
        budget: "40000",
        login: to_form(%{"code" => ""}, as: :login),
        verified: false
      )

  def handle_event("verify", %{"login" => params}, socket) do
    right? = params["code"] == "482913"
    errors = if right?, do: [], else: [code: {"is not right. Try the next one.", []}]

    {:noreply,
     assign(socket, login: to_form(params, as: :login, errors: errors), verified: right?)}
  end

  def handle_event("budget", %{"budget" => budget}, socket),
    do: {:noreply, assign(socket, budget: budget)}

  def handle_event("check", %{"invite" => params}, socket),
    do: {:noreply, assign(socket, form: invite_form(params))}

  def handle_event("invite", %{"invite" => params}, socket) do
    form = invite_form(params, required: true)

    if form.errors == [],
      do:
        {:noreply,
         socket
         |> assign(form: invite_form(%{"name" => "", "email" => ""}))
         |> LanternUI.send_toast(:success, "Invite sent to #{params["email"]}.")},
      else: {:noreply, assign(socket, form: form)}
  end

  # Nothing is required while people still type.
  defp invite_form(%{"name" => name, "email" => email} = params, opts \\ []) do
    errors =
      if(opts[:required] && name == "", do: [name: {"can't be blank", []}], else: []) ++
        if (opts[:required] || email != "") && not String.contains?(email, "@"),
          do: [email: {"must have an @", []}],
          else: []

    to_form(params, as: :invite, errors: errors, action: :validate)
  end
end
