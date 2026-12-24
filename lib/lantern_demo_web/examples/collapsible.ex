defmodule LanternDemoWeb.Examples.Collapsible do
  @moduledoc false
  use LanternDemoWeb.Site.Example

  example :advanced, "Advanced options", "Keep what few people need out of the way.", ~S"""
  <.collapsible>
    <:header>Advanced</:header>
    <.input name="timeout" id="timeout" label="Timeout in seconds" value="30" />
  </.collapsible>
  """

  example :open, "Open at first", "Start open, and let people put it away.", ~S"""
  <.collapsible open>
    <:header>Shipping address</:header>
    Priya Shah, 12 Harbour Street, Rotterdam
  </.collapsible>
  """

  example :description,
          "With what is inside",
          "Say it in short, and put a badge at the end.",
          ~S"""
          <.collapsible description="3 people, 2 teams and everybody who has the link">
            <:header><.icon name="eye" />Who may read it</:header>
            <:trailing><.badge size="sm" color="warning">1 changed</.badge></:trailing>
            Mira, Jonas and Ada.
          </.collapsible>
          """

  example :remember,
          "Remember the choice",
          "Open or close it and load the page again. The browser remembers it under this name.",
          ~S"""
          <.collapsible remember="order-history">
            <:header>History <.badge size="sm">3</.badge></:header>
            Paid, packed and shipped.
          </.collapsible>
          """

  example :patch,
          "It stays the way people left it",
          "Close it and add a comment. A change from the server does not open it again.",
          ~S"""
          <.collapsible open>
            <:header>Comments <.badge size="sm">{@comments}</.badge></:header>
            {@comments} people wrote something.
          </.collapsible>
          <p><.button phx-click="comment">Add a comment</.button></p>
          """

  example :quiet, "Without a box", "A small line for details inside other content.", ~S"""
  <.collapsible id="quiet" variant="quiet">
    <:header>Details</:header>
    Checked against the last 30 days.
  </.collapsible>
  """

  @keyboard [{["Enter"], "Open or close the section."}, {["Space"], "The same."}]
  @accessibility [
    "For several sections under each other use the accordion.",
    "Searching in the page finds text in a closed section and opens it, in browsers that support this."
  ]

  def init(socket), do: assign(socket, comments: 2)

  def handle_event("comment", _params, socket),
    do: {:noreply, update(socket, :comments, &(&1 + 1))}
end
