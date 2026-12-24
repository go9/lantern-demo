defmodule LanternDemoWeb.Examples.Diagram do
  @moduledoc false
  use LanternDemoWeb.Site.Example

  example :flow,
          "A flow chart",
          "Written as text in a post. Press the button: a new text is drawn again.",
          ~S"""
          <.diagram aspect_ratio="21/9" label="How an order is paid" source={@flow} />
          <p>
            <.button phx-click="refunds" variant="outline" size="sm">
              {if @refunds, do: "Leave out refunds", else: "Add refunds"}
            </.button>
          </p>
          """

  example :sequence,
          "A sequence chart",
          "Who sends what to whom, in order. A taller box for a taller drawing.",
          ~S"""
          <.diagram aspect_ratio="4/3" label="How people sign in with a code" source={@sign_in} />
          """

  example :text,
          "When it cannot be drawn",
          "This site's renderer knows no pie charts, so the text shows, as without JavaScript.",
          ~S"""
          <.diagram aspect_ratio="21/9" label="Orders by country" source={@pie} />
          """

  @accessibility [
    "The label is the text of the image, and a screen reader hears it also when the text shows as code.",
    "The picture is an image: nothing in it can be focused or clicked, and no script in it runs.",
    "It is drawn again in the colours of the theme when the theme changes."
  ]

  @flow """
  flowchart LR
    Cart --> Checkout --> Pay[Payment] --> Paid --> Shipped
    Pay --> Declined[Card declined]
  """

  def init(socket) do
    assign(socket,
      refunds: false,
      flow: @flow,
      sign_in: """
      sequenceDiagram
        Browser->>App: Email address
        App->>Mail: Send a code
        Mail-->>Browser: Code 418 207
        Browser->>App: Code
        App-->>Browser: Signed in
      """,
      pie: """
      pie title Orders by country
        "Germany" : 42
        "France" : 31
        "Italy" : 27
      """
    )
  end

  def handle_event("refunds", _params, socket) do
    refunds = !socket.assigns.refunds
    flow = if refunds, do: @flow <> "  Paid --> Refund[Refunded]\n", else: @flow
    {:noreply, assign(socket, refunds: refunds, flow: flow)}
  end
end
