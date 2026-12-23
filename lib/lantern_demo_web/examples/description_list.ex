defmodule LanternDemoWeb.Examples.DescriptionList do
  @moduledoc false
  use LanternDemoWeb.Site.Example

  example :stacked,
          "Stacked",
          "The label sits above its value. Wide items take the full row.",
          ~S"""
            <.description_list>
              <:item label="Customer">Priya Shah</:item>
              <:item label="Email">priya@example.com</:item>
              <:item label="Total">$148</:item>
              <:item label="Paid">22 December, 14:32</:item>
              <:item label="Note" wide>Please ring the second bell.</:item>
            </.description_list>
          """

  example :inline, "Inline", "Label and value on one line, for a narrow card.", ~S"""
  <.description_list layout="inline" columns={1}>
    <:item label="Plan">Team</:item>
    <:item label="Seats">12 of 20</:item>
    <:item label="Renews">1 March</:item>
  </.description_list>
  """

  example :dense, "Dense", "For the side of a record. Values can be controls.", ~S"""
  <.description_list layout="dense" columns={1}>
    <:item label="Status"><.badge color="warning">In progress</.badge></:item>
    <:item label="Owner">
      {@owner}
      <.button :if={@owner == "Nobody"} size="xs" phx-click="take">Take it</.button>
    </:item>
    <:item label="Due">24 December</:item>
  </.description_list>
  """

  def init(socket), do: assign(socket, owner: "Nobody")
  def handle_event("take", _params, socket), do: {:noreply, assign(socket, owner: "You")}
end
