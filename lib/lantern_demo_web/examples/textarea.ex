defmodule LanternDemoWeb.Examples.Textarea do
  @moduledoc false
  use LanternDemoWeb.Site.Example, stage: "narrow"

  example :rows,
          "A longer answer",
          "Rows set the first height. People can drag the corner.",
          ~S"""
          <.textarea id="reply" name="reply" label="Reply" rows={2} placeholder="Write a short answer" />
          """

  example :grow,
          "Grows with the text",
          "Starts at two rows, grows to eight, then scrolls.",
          ~S"""
          <.textarea id="answer" name="answer" label="Answer" rows={2} max_rows={8} />
          """

  example :limit,
          "With a limit",
          "Count on the server and say how much is left before it runs out.",
          ~S"""
          <form id="note-form" phx-change="count">
            <.textarea
              id="note"
              name="note"
              label="Note for the team"
              value={@note}
              errors={if String.length(@note) > 120, do: ["is too long"], else: []}
              help_text={"#{120 - String.length(@note)} characters left"}
            />
          </form>
          """

  example :disabled, "Disabled", "The text stays readable but cannot change.", ~S"""
  <.textarea
    id="closed"
    name="closed"
    label="Reason"
    value="Paid twice, one order refunded."
    rows={2}
    disabled
  />
  """

  example :draft,
          "A draft that stays",
          "Type, reload the page, and the text is still there. Sending it empties the field.",
          ~S"""
          <form id="reply-form" phx-submit="reply">
            <.textarea id="draft-reply" name="reply" label="Reply" draft="demo-reply" rows={2} max_rows={6} />
            <p><.button>Send</.button></p>
          </form>
          """

  def init(socket), do: assign(socket, note: "Customer asked for a call on Monday.")

  def handle_event("reply", _params, socket),
    do: {:noreply, LanternUI.clear_field(socket, "draft-reply")}

  def handle_event("count", %{"note" => note}, socket), do: {:noreply, assign(socket, note: note)}
end
