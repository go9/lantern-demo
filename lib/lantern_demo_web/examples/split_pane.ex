defmodule LanternDemoWeb.Examples.SplitPane do
  @moduledoc false
  use LanternDemoWeb.Site.Example

  example :list,
          "List and detail",
          "Drag the line between them. On a phone the server decides which side shows.",
          ~S"""
          <.split_pane
            id="inbox"
            label="Width of the list"
            mobile_pane={if @ticket, do: "secondary", else: "primary"}
          >
            <:primary>
              <.list_row
                :for={{id, title} <- @tickets}
                id={"ticket-#{id}"}
                identifier={"##{id}"}
                title={title}
                selected={@ticket == id}
                phx-click="open"
                phx-value-id={id}
              />
            </:primary>
            <:secondary>
              <div style="padding: 8px 12px">
                <p>{@tickets[@ticket] || "Choose a ticket."}</p>
                <.button :if={@ticket} size="sm" phx-click="close">Close</.button>
              </div>
            </:secondary>
          </.split_pane>
          """

  example :limits,
          "Start and limits",
          "All three are percentages. Neither side can get too small.",
          ~S"""
          <.split_pane id="editor" label="Width of the outline" size={25} min={20} max={50}>
            <:primary>
              <div style="padding: 8px 12px">Outline</div>
            </:primary>
            <:secondary>
              <div style="padding: 8px 12px">Between 20 and 50 percent for the outline.</div>
            </:secondary>
          </.split_pane>
          """

  example :remember,
          "Remember the width",
          "With storage_key the browser keeps it. Reload the page to see it.",
          ~S"""
          <.split_pane id="reports" label="Width of the reports" storage_key="demo-reports">
            <:primary>
              <div style="padding: 8px 12px">Reports</div>
            </:primary>
            <:secondary>
              <div style="padding: 8px 12px">Sales in December</div>
            </:secondary>
          </.split_pane>
          """

  @keyboard [
    {["→"], "Make the first side 1 percent wider. With Shift, 10."},
    {["←"], "Make it narrower."},
    {["Home"], "Go to the smallest width."},
    {["End"], "Go to the largest width."}
  ]

  def init(socket),
    do:
      assign(socket,
        ticket: nil,
        tickets: %{"241" => "Export times out", "240" => "Invite by link"}
      )

  def handle_event("open", %{"id" => id}, socket), do: {:noreply, assign(socket, ticket: id)}
  def handle_event("close", _params, socket), do: {:noreply, assign(socket, ticket: nil)}
end
