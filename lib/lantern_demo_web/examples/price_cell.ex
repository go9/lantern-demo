defmodule LanternDemoWeb.Examples.PriceCell do
  @moduledoc false
  use LanternDemoWeb.Site.Example

  example :condition,
          "Pick one",
          "Name and price in one button. The number in the corner is what you already have.",
          ~S"""
          <.price_cell_group label="Condition">
            <.price_cell
              :for={{name, price, held} <- @conditions}
              label={name}
              price={price}
              count={held}
              selected={name == @condition}
              phx-click="pick"
              phx-value-name={name}
            />
          </.price_cell_group>
          """

  example :missing, "No price, or not for sale", "A dash says that the price is unknown.", ~S"""
  <.price_cell_group label="Size">
    <.price_cell label="S" price="$18" />
    <.price_cell label="M" />
    <.price_cell label="L" price="$18" disabled />
  </.price_cell_group>
  """

  example :plain, "Without prices", "For the other choice next to it, in the same shape.", ~S"""
  <.price_cell_group label="Glaze">
    <.price_cell
      :for={glaze <- ~w(Blue Green Terracotta)}
      label={glaze}
      show_price={false}
      selected={glaze == @glaze}
      phx-click="glaze"
      phx-value-name={glaze}
    />
  </.price_cell_group>
  """

  @keyboard [{"Tab", "Goes to the next option."}, {"Enter or Space", "Picks it."}]
  @accessibility ["Each option says if it is picked. The label names the group."]

  def init(socket) do
    assign(socket,
      conditions: [
        {"New", "$46", nil},
        {"Like new", "$39", 2},
        {"Used", "$28", 1},
        {"Chipped", "$12", nil}
      ],
      condition: "Like new",
      glaze: "Green"
    )
  end

  def handle_event("pick", %{"name" => name}, socket),
    do: {:noreply, assign(socket, condition: name)}

  def handle_event("glaze", %{"name" => name}, socket),
    do: {:noreply, assign(socket, glaze: name)}
end
