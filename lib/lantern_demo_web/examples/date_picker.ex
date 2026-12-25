defmodule LanternDemoWeb.Examples.DatePicker do
  @moduledoc false
  use LanternDemoWeb.Site.Example, stage: "narrow"

  example :date, "Date", "People can type the date or open the calendar.", ~S"""
  <form id="due-form" phx-change="due">
    <.date_picker id="due" name="due" label="Due date" value={@due} />
  </form>
  <p>{if @due == "", do: "No due date.", else: "The server has #{@due}."}</p>
  """

  example :form,
          "In a form",
          "With field it takes the name, value and errors from the form. This one refuses a weekend.",
          ~S"""
          <.form for={@visit} id="visit-form" phx-change="visit" phx-submit="book">
            <.stack gap="sm">
              <.date_picker
                field={@visit[:day]}
                label="Visit us on"
                help_text="Monday to Friday."
                min={~D[2026-12-21]}
                week_start={1}
                required
              />
              <div><.button type="submit">Book</.button></div>
            </.stack>
          </.form>
          """

  example :time, "Date and time", "For a moment, such as a release or a call.", ~S"""
  <.date_time_picker
    id="release"
    name="release"
    label="Release at"
    value={~N[2026-12-24 08:45:00]}
  />
  """

  example :clock, "Time", "For something that happens every day.", ~S"""
  <.time_picker id="digest" name="digest" label="Send the daily report at" value={~T[07:30:00]} />
  """

  example :range,
          "Period",
          "The first click is the first day, the second the last.",
          ~S"""
          <.form for={@period} id="period-form" phx-change="period">
            <.date_range_picker
              label="Report for"
              start_field={@period[:from]}
              end_field={@period[:to]}
            />
          </.form>
          <p>{@days}</p>
          """

  example :format,
          "Another order, 24 hours",
          "Set it once for the whole app in its config, or for one field with format.",
          ~S"""
          <.date_time_picker
            id="train"
            name="train"
            label="Train leaves at"
            value={~N[2026-12-24 14:30:00]}
            format="dd.mm.yyyy 24h"
            week_start={1}
          />
          """

  example :hidden,
          "Out of the way",
          "A hidden input with the same id keeps the day in the form while the field is gone, so it is still there when people come back to it.",
          ~S"""
          <form id="publish-form" phx-change="publish">
            <.stack gap="sm">
              <.switch id="publish-now" name="now" label="Publish right away" checked={@now} />
              <.date_picker :if={!@now} id="publish-on" name="day" label="Publish on" value={@day} />
              <input :if={@now} type="hidden" id="publish-on" name="day" value={@day} />
            </.stack>
          </form>
          <p>Day in the form: {if @day == "", do: "none", else: @day}</p>
          """

  example :disabled, "Disabled", "It is dimmed, and the form leaves it out.", ~S"""
  <.date_picker id="signed" name="signed" label="Signed on" value={~D[2026-12-01]} disabled />
  """

  @keyboard [
    {["Tab"], "Go to the field, then to the calendar button."},
    {["Alt", "↓"], "Open the calendar."},
    {["←", "→"], "In the field: previous or next part. In the calendar: day."},
    {["↑", "↓"], "In the field: raise or lower the part. In the calendar: week."},
    {["Home", "End"],
     "In the field: smallest or largest value. In the calendar: ends of the week."},
    {["PageUp", "PageDown"], "In the calendar: previous or next month. With Shift: year."},
    {["Enter"], "In the calendar: pick the day and close."},
    {["Esc"], "Close the calendar."}
  ]

  @accessibility [
    "The parts of a field are one tab stop. Everything the calendar does can be typed or pasted too.",
    "The label names the group of parts. An error is announced with it.",
    "The calendar is a dialog: it keeps the focus until it closes, then gives it back."
  ]

  def init(socket) do
    socket
    |> assign(due: "2026-12-24", day: "2026-12-28", now: false)
    |> visit(%{"day" => "2026-12-26"})
    |> period(%{"from" => "2026-12-01", "to" => "2026-12-22"})
  end

  def handle_event("due", %{"due" => due}, socket), do: {:noreply, assign(socket, due: due)}

  def handle_event("publish", %{"day" => day} = params, socket),
    do: {:noreply, assign(socket, day: day, now: params["now"] == "true")}

  def handle_event("visit", %{"visit" => params}, socket), do: {:noreply, visit(socket, params)}

  def handle_event("book", %{"visit" => params}, socket) do
    socket = visit(socket, params)

    if socket.assigns.visit.errors == [],
      do: {:noreply, LanternUI.send_toast(socket, :success, "Booked for #{params["day"]}.")},
      else: {:noreply, socket}
  end

  def handle_event("period", %{"period" => params}, socket),
    do: {:noreply, period(socket, params)}

  defp visit(socket, params) do
    errors =
      case Date.from_iso8601(params["day"] || "") do
        {:ok, day} -> if Date.day_of_week(day) > 5, do: [day: {"We are closed that day.", []}]
        _ -> [day: {"Choose a day.", []}]
      end

    assign(socket, visit: to_form(params, as: :visit, errors: errors || []))
  end

  defp period(socket, params) do
    days =
      with {:ok, from} <- Date.from_iso8601(params["from"] || ""),
           {:ok, to} <- Date.from_iso8601(params["to"] || "") do
        if Date.after?(from, to),
          do: "The first day is after the last.",
          else: "#{Date.diff(to, from) + 1} days"
      else
        _ -> "Choose both days."
      end

    assign(socket, period: to_form(params, as: :period), days: days)
  end
end
