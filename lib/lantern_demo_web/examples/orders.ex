defmodule LanternDemoWeb.Examples.Orders do
  @moduledoc "The orders page of a shop. Shipping or refunding an order changes the numbers and the chart."
  use Phoenix.LiveComponent
  use LanternUI

  @today ~D[2026-12-22]

  # Revenue in dollars for the 13 days before today, and for the 14 days before those.
  @recent [612, 548, 701, 834, 790, 655, 720, 868, 912, 845, 1010, 934, 881]
  @before [498, 530, 462, 575, 610, 588, 540, 603, 655, 590, 634, 671, 640, 618]

  @orders [
    %{
      id: "1048",
      customer: "Priya Shah",
      email: "priya@example.com",
      items: "Desk lamp, 2 bulbs",
      total: 148,
      at: "14:32",
      status: :paid
    },
    %{
      id: "1047",
      customer: "Tom Becker",
      email: "tom@example.com",
      items: "Standing desk",
      total: 429,
      at: "13:05",
      status: :paid
    },
    %{
      id: "1046",
      customer: "Lena Fischer",
      email: "lena@example.com",
      items: "Notebook, 3 pens",
      total: 36,
      at: "11:48",
      status: :shipped
    },
    %{
      id: "1045",
      customer: "Marcus Hill",
      email: "marcus@example.com",
      items: "Monitor arm",
      total: 119,
      at: "10:21",
      status: :paid
    },
    %{
      id: "1044",
      customer: "Sofia Rossi",
      email: "sofia@example.com",
      items: "Office chair",
      total: 289,
      at: "09:40",
      status: :shipped
    },
    %{
      id: "1043",
      customer: "Dan Okafor",
      email: "dan@example.com",
      items: "Cable tray",
      total: 24,
      at: "08:15",
      status: :refunded
    }
  ]

  def mount(socket), do: {:ok, assign(socket, orders: @orders, scope: "all")}

  def update(assigns, socket),
    do: {:ok, socket |> assign(id: assigns.id, selected: assigns[:order] || "1048") |> count()}

  def handle_event("scope", %{"tab" => scope}, socket),
    do: {:noreply, assign(socket, scope: scope)}

  def handle_event("ship", _params, socket), do: {:noreply, put_status(socket, :shipped)}

  def handle_event("refund", _params, socket),
    do: {:noreply, socket |> put_status(:refunded) |> LanternUI.close_dialog("orders-refund")}

  defp put_status(%{assigns: %{order: %{id: id}}} = socket, status) do
    socket
    |> update(:orders, fn orders ->
      Enum.map(orders, &if(&1.id == id, do: %{&1 | status: status}, else: &1))
    end)
    |> count()
    |> LanternUI.send_toast(:success, "Order ##{id} #{status}.")
  end

  defp count(%{assigns: %{orders: orders, selected: id}} = socket) do
    kept = Enum.reject(orders, &(&1.status == :refunded))
    revenue = kept |> Enum.map(& &1.total) |> Enum.sum()

    assign(socket,
      order: Enum.find(orders, hd(orders), &(&1.id == id)),
      stats: [
        {"Revenue today", money(revenue)},
        {"To ship", Enum.count(orders, &(&1.status == :paid))},
        {"Average order", money(if(kept == [], do: 0, else: round(revenue / length(kept))))},
        {"Refunded today", Enum.count(orders, &(&1.status == :refunded))}
      ],
      series: [
        %{
          id: "recent",
          label: "Last 14 days",
          color: "var(--lantern-accent)",
          points: points(@recent ++ [revenue])
        },
        %{
          id: "before",
          label: "14 days before",
          color: "var(--lantern-fg-subtle)",
          points: points(@before)
        }
      ]
    )
  end

  defp points(values),
    do: for({value, i} <- Enum.with_index(values), do: %{x: Date.add(@today, i - 13), y: value})

  defp money(dollars) when dollars >= 1000,
    do:
      "$#{div(dollars, 1000)},#{dollars |> rem(1000) |> to_string() |> String.pad_leading(3, "0")}"

  defp money(dollars), do: "$#{dollars}"

  defp shown(orders, "all"), do: orders
  defp shown(orders, "ship"), do: Enum.filter(orders, &(&1.status == :paid))

  # {status glyph, badge color, words}
  defp state(:paid), do: {:in_progress, "warning", "To ship"}
  defp state(:shipped), do: {:done, "success", "Shipped"}
  defp state(:refunded), do: {:cancelled, "neutral", "Refunded"}
end
