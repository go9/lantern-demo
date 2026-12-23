defmodule LanternDemoWeb.Examples.ListRow do
  @moduledoc false
  use LanternDemoWeb.Site.Example

  example :links, "Tickets", "The whole row is one link. The open one is marked.", ~S"""
  <.list_row
    :for={{id, title, status, date} <- @tickets}
    identifier={"##{id}"}
    title={title}
    patch={"/components/list-row?ticket=#{id}"}
    selected={id == @ticket}
  >
    <:leading><.status_glyph status={status} /></:leading>
    <:trailing>{date}</:trailing>
  </.list_row>
  """

  example :people,
          "Two lines",
          "The subtitle carries what people need to pick the right one.",
          ~S"""
          <.list_row title="Priya Shah" subtitle="priya@example.com">
            <:leading><.avatar initials="PS" size="sm" /></:leading>
            <:trailing>
              <.badge color="accent">Admin</.badge>
            </:trailing>
          </.list_row>
          <.list_row title="Tom Becker" subtitle="tom@example.com">
            <:leading><.avatar initials="TB" size="sm" /></:leading>
            <:trailing>
              <.badge>Member</.badge>
            </:trailing>
          </.list_row>
          """

  example :parent, "With its parent", "Say where the item belongs, in front of its title.", ~S"""
  <.list_row parent="Billing" title="Retry failed refunds">
    <:meta>
      <.badge size="sm" variant="outline">api</.badge>
    </:meta>
    <:trailing>24 Dec</:trailing>
  </.list_row>
  """

  def init(socket) do
    assign(socket,
      tickets: [
        {"241", "Export times out", "in_progress", "24 Dec"},
        {"240", "Invite by link", "todo", "22 Dec"},
        {"238", "Fix login redirect", "done", "19 Dec"}
      ]
    )
  end

  def params(params, socket), do: assign(socket, ticket: params["ticket"] || "241")
end
