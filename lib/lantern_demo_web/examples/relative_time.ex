defmodule LanternDemoWeb.Examples.RelativeTime do
  @moduledoc false
  use LanternDemoWeb.Site.Example

  example :past, "How long ago", "Point at it to see the full date, in your own time zone.", ~S"""
  <p>Paid <.relative_time datetime={@paid_at} /></p>
  """

  example :list, "In a list", "Short enough for a column.", ~S"""
  <.table>
    <.table_head>
      <:col>Invoice</:col>
      <:col>Paid</:col>
    </.table_head>
    <.table_body>
      <.table_row :for={{number, paid_at} <- @invoices}>
        <:cell>{number}</:cell>
        <:cell><.relative_time datetime={paid_at} /></:cell>
      </.table_row>
    </.table_body>
  </.table>
  """

  example :future, "How soon", "A date that is still to come works the same way.", ~S"""
  <p>Your trial ends <.relative_time datetime={@trial_ends_at} />.</p>
  """

  example :live, "It stays right", "Press the button and wait a minute.", ~S"""
  <p>
    <.button phx-click="save">Save</.button>
    <span :if={@saved_at}>Saved <.relative_time datetime={@saved_at} /></span>
  </p>
  """

  example :format, "The time itself", "In the time zone and the language of the reader.", ~S"""
  <.table>
    <.table_body>
      <.table_row :for={format <- ~w(date datetime time full numeric numeric_full)}>
        <:cell>{format}</:cell>
        <:cell><.relative_time datetime={@paid_at} format={format} /></:cell>
      </.table_row>
      <.table_row>
        <:cell>nothing yet</:cell>
        <:cell><.relative_time datetime={nil} empty="Never" /></:cell>
      </.table_row>
    </.table_body>
  </.table>
  """

  example :elapsed, "How long", "It counts each second until there is an end.", ~S"""
  <p>
    Backup runs for <.relative_time datetime={@paid_at} format="elapsed" />. The last one took
    <.relative_time datetime={@paid_at} until={DateTime.add(@paid_at, 3840)} format="elapsed" />.
  </p>
  """

  @accessibility [
    "A screen reader says the short text and then the full date.",
    "The full date is also the tooltip. A phone does not show it, so write out a date that people act on."
  ]

  def init(socket) do
    ago = &DateTime.add(DateTime.utc_now(), -&1)

    assign(socket,
      paid_at: ago.(200),
      invoices: [{"1047", ago.(200)}, {"1046", ago.(2 * 3600)}, {"1031", ago.(12 * 86_400)}],
      trial_ends_at: ago.(-9 * 86_400 - 60),
      saved_at: nil
    )
  end

  def handle_event("save", _params, socket),
    do: {:noreply, assign(socket, saved_at: DateTime.utc_now())}
end
