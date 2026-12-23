defmodule LanternDemoWeb.Examples.TagsInput do
  @moduledoc false
  use LanternDemoWeb.Site.Example, stage: "narrow"

  example :field,
          "In a form",
          "Type and press Enter, or a comma, or paste a whole list. This server takes five at most.",
          ~S"""
          <.form for={@form} id="ticket-form" phx-change="edit" phx-submit="save">
            <.stack gap="md">
              <.tags_input field={@form[:labels]} label="Labels" placeholder="Add a label" />
              <div>
                <.button variant="solid">Save {length(@labels)} labels</.button>
              </div>
            </.stack>
          </.form>
          """

  example :errors, "Checked by the server", "The server looks at the whole list.", ~S"""
  <form id="invite-form" phx-change="invite">
    <.tags_input
      name="emails"
      label="Invite"
      value={@emails}
      errors={for email <- @emails, not String.contains?(email, "@"), do: "“#{email}” is not an email address"}
      help_text="Email addresses, with commas between them."
    />
  </form>
  """

  example :suggestions,
          "Suggestions",
          "A datalist offers what others used. People can still type their own.",
          ~S"""
          <.tags_input name="skills" label="Skills" value={["Elixir"]} list="known-skills" />
          <datalist id="known-skills">
            <option :for={skill <- ~w(Elixir Phoenix Postgres Figma Copywriting)} value={skill}></option>
          </datalist>
          """

  example :disabled, "Disabled", "To read, not to change.", ~S"""
  <.tags_input name="region" label="Regions" value={~w(Europe Asia)} disabled />
  """

  @keyboard [
    {["Enter"], "Add what you typed. In an empty field it submits the form."},
    {[","], "Add what you typed."},
    {["Backspace"], "In an empty field: remove the last tag."},
    {["←"], "Go to the tags. Delete removes one."}
  ]
  @accessibility ["A screen reader hears which tag was added or removed."]

  def init(socket),
    do: socket |> labels(~w(printer urgent)) |> assign(emails: ["ada@acme.test"])

  def handle_event("edit", %{"ticket" => %{"labels" => labels}}, socket),
    do: {:noreply, labels(socket, labels)}

  def handle_event("save", _params, socket),
    do:
      {:noreply,
       LanternUI.send_toast(socket, :success, "Saved: #{Enum.join(socket.assigns.labels, ", ")}")}

  def handle_event("invite", %{"emails" => emails}, socket),
    do: {:noreply, assign(socket, emails: Enum.reject(emails, &(&1 == "")))}

  defp labels(socket, labels) do
    labels = labels |> Enum.reject(&(&1 == "")) |> Enum.take(5)
    assign(socket, labels: labels, form: to_form(%{"labels" => labels}, as: :ticket))
  end
end
