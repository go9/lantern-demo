defmodule LanternDemoWeb.BlocksLive.Samples do
  @moduledoc "Made-up data for the editor and the request log."

  @text """
  Hello {{first_name}},

  your workspace {{workspace}} is ready. Three things are worth doing on the first day:

  1. Invite the people you work with. They get a link, and it works for seven days.
  2. Connect your calendar, so that nobody plans a delivery on a day off.
  3. Import your orders. A CSV file with a column for the number and one for the date is enough.

  Nothing you try in the first two weeks costs anything, and you can remove all of it with one button.

  When something is unclear, answer this email. A person reads it, usually within the hour, on weekdays from eight to six.

  See you soon,
  the team at {{company}}
  """

  def template,
    do: %{"text" => @text, "subject" => "Your workspace is ready", "audience" => "New customers"}

  def versions do
    now = DateTime.utc_now()
    ago = &DateTime.add(now, -&1, :minute)

    [
      %{number: 4, saved_at: ago.(24), text: @text},
      %{
        number: 3,
        saved_at: ago.(60 * 26),
        text: String.replace(@text, "Three things are", "A few things are")
      },
      %{
        number: 2,
        saved_at: ago.(60 * 24 * 6),
        text: @text |> String.split("When something") |> hd() |> Kernel.<>("See you soon")
      },
      %{
        number: 1,
        saved_at: ago.(60 * 24 * 40),
        text: "Hello {{first_name}},\n\nyour workspace {{workspace}} is ready."
      }
    ]
  end

  @calls [
    {"GET", "/v1/orders?status=open&limit=50", 200, 38},
    {"POST", "/v1/orders", 201, 112},
    {"GET", "/v1/orders/ord_4821", 200, 21},
    {"POST", "/v1/orders", 422, 47},
    {"PATCH", "/v1/customers/cus_1190", 200, 64},
    {"GET", "/v1/products?in_stock=true", 200, 29},
    {"POST", "/v1/refunds", 500, 3012},
    {"DELETE", "/v1/webhooks/wh_77", 204, 18},
    {"GET", "/v1/customers/cus_9999", 404, 12}
  ]

  def requests do
    now = DateTime.utc_now()

    for i <- 0..119 do
      {method, path, status, duration} = Enum.at(@calls, rem(i, length(@calls)))

      %{
        id: "req_#{Integer.to_string(98_304 - i * 7, 36) |> String.downcase()}",
        method: method,
        path: path,
        status: status,
        duration: duration + rem(i * 13, 17),
        at: DateTime.add(now, -i * 47, :second),
        key: if(rem(i, 4) == 0, do: "Staging", else: "Production"),
        response: response(status)
      }
    end
  end

  defp response(204), do: []

  defp response(status) when status < 300 do
    [
      "{",
      ~s(  "id": "ord_4821",),
      ~s(  "status": "open",),
      ~s(  "customer": "cus_1190",),
      ~s(  "total": 129.5,),
      ~s(  "currency": "EUR",),
      ~s(  "note": "Leave it with the neighbours at number 14 when nobody opens the door."),
      "}"
    ]
  end

  defp response(422), do: error("address_incomplete", "The address has no postcode.")
  defp response(404), do: error("not_found", "There is no customer cus_9999.")
  defp response(500), do: error("timeout", "The payment provider did not answer in 3 seconds.")

  defp error(code, message),
    do: ["{", ~s(  "error": "#{code}",), ~s(  "message": "#{message}"), "}"]
end
