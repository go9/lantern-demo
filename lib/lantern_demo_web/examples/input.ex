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

  @accessibility [
    "The label, the help text and the error are tied to the field, so a screen reader reads them together.",
    "A placeholder is not a label. Always set label, or aria-label where there is no room."
  ]

  def init(socket), do: assign(socket, form: invite_form(%{"name" => "", "email" => ""}))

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
