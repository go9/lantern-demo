defmodule LanternDemoWeb.Examples.Agent.ApprovalExpired do
  @moduledoc false
  use LanternDemoWeb.Site.Example

  @why "Pistachio is down to 2 tubs at Mission St."
  @waiting [state: "waiting", reason: @why, note: nil]

  example :restock, "A request with a deadline", "Answer it, or watch what happens.", ~S"""
  <.approval_expired
    id="restock"
    state={@restock.state}
    title="Send the restock order to Polar Freezer Co.?"
    reason={@restock.reason}
    note={@restock.note}
    expires_at={@restock.expires_at}
    undo="Undo"
    on_submit="restock"
  >
    <:icon>
      <svg
        viewBox="0 0 24 24"
        fill="none"
        stroke="currentColor"
        stroke-width="1.8"
        stroke-linecap="round"
        stroke-linejoin="round"
      >
        <path d="M3 6h11v10H3zM14 10h4l3 3v3h-7" />
        <circle cx="7" cy="17.5" r="1.8" />
        <circle cx="17" cy="17.5" r="1.8" />
      </svg>
    </:icon>
    12 tubs pistachio, 8 salted caramel · <code>$486.00</code>
  </.approval_expired>
  """

  script(
    :restock,
    ask(12) ++
      [
        {3200, state: "expired", reason: "Nobody answered in time", note: "Asked at 2:41 PM"},
        {2800, [expires_at: from_now(18)] ++ @waiting},
        {2600,
         state: "timed_out", reason: "Scoop moved on and held the order", note: "Asked at 2:41 PM"},
        {2800, [expires_at: from_now(23)] ++ @waiting},
        {2400, state: "sending", note: "Sending order…"},
        {1100, state: "failed", reason: "Supplier didn't respond", note: "Asked at 2:41 PM"},
        {2800, state: "sending", reason: @why, note: "Sending order…"},
        {1100, state: "approved", note: "Approved restock order to Polar Freezer Co."}
      ]
  )

  example :expired, "Expired", "Your server closed it. One button to ask again.", ~S"""
  <.approval_expired
    id="expired"
    state="expired"
    title="Send the restock order to Polar Freezer Co.?"
    reason="Nobody answered in time"
    note="Asked at 2:41 PM"
    on_submit="other"
  />
  """

  example :timed_out, "Timed out", "The agent went on without an answer.", ~S"""
  <.approval_expired
    id="timed-out"
    state="timed_out"
    title="Send the restock order to Polar Freezer Co.?"
    reason="Scoop moved on and held the order"
    note="Asked at 2:41 PM"
    on_submit="other"
  />
  """

  example :failed, "Failed", "Approved, but it did not work.", ~S"""
  <.approval_expired
    id="failed"
    state="failed"
    title="Send the restock order to Polar Freezer Co.?"
    reason="Supplier didn't respond"
    note="Asked at 2:41 PM"
    on_submit="other"
  />
  """

  example :over,
          "Approved and declined",
          "One line is left, with a way back if you offer one.",
          ~S"""
          <.approval_expired
            id="approved"
            state="approved"
            title="Send the restock order?"
            note="Approved restock order to Polar Freezer Co."
            undo="Undo"
            on_submit="other"
          />
          <.approval_expired
            id="declined"
            state="declined"
            title="Send the restock order?"
            note="Declined restock order to Polar Freezer Co."
            on_submit="other"
          />
          """

  @keyboard [
    {["Enter"], "Approves while the focus is in the card. The button shows the key then."}
  ]
  @accessibility [
    "When a button goes, the focus stays on the card.",
    "Screen readers hear a new state once, with its reason. The countdown stays silent.",
    "The buttons are submit buttons of a form."
  ]

  def handle_event("restock", %{"answer" => answer}, socket),
    do: {:noreply, play(socket, :restock, answer(answer, socket.assigns.restock.state))}

  def handle_event("other", %{"answer" => answer}, socket),
    do: {:noreply, LanternUI.send_toast(socket, :info, "The server got \"#{answer}\".")}

  defp answer("decline", _),
    do: [{0, state: "declined", note: "Declined restock order to Polar Freezer Co."}]

  defp answer(answer, state) when answer == "approve" or state == "failed" do
    [
      {0, state: "sending", reason: @why, note: "Sending order…"},
      {900, state: "approved", note: "Approved restock order to Polar Freezer Co."}
    ]
  end

  defp answer(_ask_again, _state) do
    ask(12) ++
      [{12_000, state: "expired", reason: "Nobody answered in time", note: "Asked at 2:41 PM"}]
  end

  defp ask(seconds), do: [{0, [expires_at: from_now(seconds)] ++ @waiting}]
  defp from_now(seconds), do: DateTime.add(DateTime.utc_now(), seconds)
end
