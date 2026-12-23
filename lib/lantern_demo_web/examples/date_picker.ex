defmodule LanternDemoWeb.Examples.DatePicker do
  @moduledoc false
  use LanternDemoWeb.Site.Example, stage: "narrow"

  example :date, "Date", "People can type the date or open the calendar.", ~S"""
  <form id="due-form" phx-submit="due">
    <.stack gap="sm">
      <.date_picker
        id="due"
        name="due"
        label="Due date"
        value={@due}
        min="2026-12-01"
        week_start={1}
      />
      <div><.button type="submit" size="sm">Save</.button></div>
    </.stack>
  </form>
  <p>{if @due == "", do: "No due date.", else: "The server has #{@due}."}</p>
  """

  example :range,
          "Period",
          "Two fields that belong together. The server checks their order when you submit.",
          ~S"""
          <.form for={@period} id="period-form" phx-submit="period">
            <.date_range_picker
              id="period"
              label="Report for"
              start_field={@period[:from]}
              end_field={@period[:to]}
              week_start={1}
            />
            <.button type="submit" size="sm">Count the days</.button>
          </.form>
          <p>{@days}</p>
          """

  example :time, "Date and time", "For moments such as a release or a call.", ~S"""
  <.date_time_picker
    id="release"
    name="release"
    label="Release at"
    value={~N[2026-12-24 08:45:00]}
    week_start={1}
  />
  """

  example :clock, "Time", "For something that happens every day.", ~S"""
  <.time_picker id="digest" name="digest" label="Send the daily report at" value={~T[07:30:00]} />
  """

  @keyboard [
    {["↑"], "Raise the marked part, such as the month."},
    {["↓"], "Lower the marked part."},
    {["→"], "Go to the next part."}
  ]

  def init(socket),
    do:
      assign(socket, due: "2026-12-24") |> period(%{"from" => "2026-12-01", "to" => "2026-12-22"})

  def handle_event("due", %{"due" => due}, socket), do: {:noreply, assign(socket, due: due)}

  def handle_event("period", %{"period" => params}, socket),
    do: {:noreply, period(socket, params)}

  defp period(socket, params) do
    days =
      with {:ok, from} <- Date.from_iso8601(params["from"] || ""),
           {:ok, to} <- Date.from_iso8601(params["to"] || "") do
        if Date.after?(from, to),
          do: "The start is after the end.",
          else: "#{Date.diff(to, from) + 1} days"
      else
        _ -> "Choose both days."
      end

    assign(socket, period: to_form(params, as: :period), days: days)
  end
end
