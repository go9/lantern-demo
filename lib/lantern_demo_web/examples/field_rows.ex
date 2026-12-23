defmodule LanternDemoWeb.Examples.FieldRows do
  @moduledoc false
  use LanternDemoWeb.Site.Example

  example :form,
          "In a form",
          "Adding and removing are changes of the form, so what people typed stays.",
          ~S"""
          <.form for={@shop} id="shop" phx-change="shop" phx-submit="save">
            <.field_rows field={@shop[:links]} label="Links" add="Add a link" max={4}>
              <:row :let={link}>
                <.input field={link[:title]} aria-label="Title" placeholder="Title" size="sm" />
                <.input field={link[:url]} aria-label="Address" placeholder="https://" size="sm" />
              </:row>
              <:empty>No links yet.</:empty>
            </.field_rows>
          </.form>
          """

  example :rows, "Without a form", "You hold the rows, and each button sends an event.", ~S"""
  <form id="alerts-form" phx-change="alerts">
    <.field_rows rows={@emails} label="Alerts go to" on_add="add" on_remove="remove">
      <:row :let={email}>
        <.input type="email" name="emails[]" value={email} aria-label="E-mail" size="sm" />
      </:row>
    </.field_rows>
  </form>
  """

  example :off,
          "Only to look at",
          "Disabled takes the buttons away. Turn the fields off yourself.",
          ~S"""
          <.field_rows rows={["ada@example.com"]} label="Invoices go to" disabled>
            <:row :let={email}>
              <.input name="invoices[]" value={email} aria-label="E-mail" size="sm" disabled />
            </:row>
          </.field_rows>
          """

  @keyboard [{["Tab"], "Go to the next field, and to the button that removes the row."}]

  @accessibility [
    "The label names the group. Give each field an aria-label, because a row has no labels.",
    "The button of a row says which one it removes."
  ]

  def init(socket) do
    assign(socket,
      emails: ["ada@example.com"],
      shop: shop([%{"title" => "Menu", "url" => "https://example.com/menu"}])
    )
  end

  # With Ecto these three lines are `sort_param` and `drop_param` of `cast_embed`.
  def handle_event("shop", %{"shop" => shop}, socket) do
    order = Map.get(shop, "links_sort", []) -- Map.get(shop, "links_drop", [])

    {:noreply,
     assign(socket,
       shop: shop(Enum.map(order, &(shop["links"][&1] || %{"title" => "", "url" => ""})))
     )}
  end

  def handle_event("alerts", params, socket),
    do: {:noreply, assign(socket, emails: params["emails"] || [])}

  def handle_event("add", _params, socket),
    do: {:noreply, update(socket, :emails, &(&1 ++ [""]))}

  def handle_event("remove", %{"index" => index}, socket),
    do: {:noreply, update(socket, :emails, &List.delete_at(&1, String.to_integer(index)))}

  defp shop(links) do
    links = for {link, index} <- Enum.with_index(links), into: %{}, do: {"#{index}", link}
    to_form(%{"links" => links}, as: "shop")
  end
end
