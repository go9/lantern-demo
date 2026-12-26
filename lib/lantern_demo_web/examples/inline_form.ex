defmodule LanternDemoWeb.Examples.InlineForm do
  @moduledoc false
  use LanternDemoWeb.Site.Example

  example :form,
          "A few fields",
          "It opens below the button, takes the focus, and gives it back. Escape is Cancel.",
          ~S"""
          <.stack>
            <div><.button phx-click="open" phx-value-form="invite">Invite someone</.button></div>
            <.inline_form
              :if={@open == "invite"}
              id="invite"
              submit_label="Send invitation"
              error={@error}
              on_submit="invite"
              on_cancel="cancel"
            >
              <.input name="email" value={@email} label="Email" autocomplete="off" />
              <.select id="invite-role" name="role" value="member" label="Role" options={[{"Member", "member"}, {"Admin", "admin"}]} />
            </.inline_form>
            <.form_status saved={@invited && "Invited #{@invited}"} />
          </.stack>
          """

  example :question,
          "A question",
          "Without fields. The title says what happens, the button what it does.",
          ~S"""
          <.stack>
            <div>
              <.button phx-click={if @archived, do: "restore", else: "open"} phx-value-form="archive">
                {if @archived, do: "Restore Website", else: "Archive Website"}
              </.button>
            </div>
            <.inline_form
              :if={@open == "archive"}
              id="archive"
              title="Archive Website?"
              description="Its pages stop. Restore brings everything back."
              submit_label="Archive"
              on_submit="archive"
              on_cancel="cancel"
            />
          </.stack>
          """

  example :confirm,
          "Type the name",
          "For what cannot come back. The button unlocks when the name is right.",
          ~S"""
          <.stack>
            <div><.button phx-click="open" phx-value-form="delete">Delete Website</.button></div>
            <.inline_form
              :if={@open == "delete"}
              id="delete"
              title="Delete Website?"
              description="Its 12 tickets are deleted too. This cannot be undone."
              confirm="Website"
              submit_label="Delete"
              color="danger"
              on_submit="delete"
              on_cancel="cancel"
            />
          </.stack>
          """

  @keyboard [
    {["Enter"], "In a field: send the form."},
    {["Esc"], "Close it. An open list in it closes first."}
  ]

  @accessibility [
    "The focus moves to the first field, or to Cancel when there is none.",
    "When it closes, the focus goes back to the button that opened it.",
    "An error is said as soon as it is there, and what people typed stays."
  ]

  def init(socket),
    do: assign(socket, open: nil, error: nil, email: "", invited: nil, archived: false)

  def handle_event("open", %{"form" => form}, socket),
    do: {:noreply, assign(socket, open: form, error: nil, email: "", invited: nil)}

  def handle_event("cancel", _params, socket), do: {:noreply, assign(socket, open: nil)}

  def handle_event("invite", %{"email" => email}, socket) do
    if email =~ "@",
      do: {:noreply, assign(socket, open: nil, invited: email)},
      else: {:noreply, assign(socket, email: email, error: "This is not an email address.")}
  end

  def handle_event("archive", _params, socket),
    do: {:noreply, assign(socket, open: nil, archived: true)}

  def handle_event("restore", _params, socket), do: {:noreply, assign(socket, archived: false)}

  def handle_event("delete", %{"confirm" => "Website"}, socket),
    do:
      {:noreply,
       socket
       |> assign(open: nil)
       |> LanternUI.send_toast(:info, "This is where the project goes away.")}
end
