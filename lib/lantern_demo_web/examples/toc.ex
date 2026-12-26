defmodule LanternDemoWeb.Examples.Toc do
  @moduledoc false
  use LanternDemoWeb.Site.Example, framed: [:article]

  example :article,
          "A long page",
          "The list stands beside the title and stays there, and the mark follows the text. On a phone the list is one closed row under the title.",
          ~S"""
          <article style="max-width: 62rem; margin: 0 auto">
            <.toc>
              <:title><h1>Returns</h1></:title>
              <:item :for={part <- @parts} for={part.id}>{part.title}</:item>
              <.prose>
                <p>How to send something back, and when the money arrives.</p>
                <%= for part <- @parts do %>
                  <h2 id={part.id}>{part.title}</h2>
                  <p :for={text <- part.text}>{text}</p>
                <% end %>
                <.button :if={length(@parts) == 6} phx-click="add-part">Add a part</.button>
              </.prose>
            </.toc>
          </article>
          """

  example :panel,
          "In a panel",
          "It follows whatever scrolls the text. The title can be yours.",
          ~S"""
          <div style="height: 13rem; overflow: auto" tabindex="0" role="region" aria-label="Contract">
            <.toc label="In this contract">
              <:item for="contract-price">Price</:item>
              <:item for="contract-delivery">Delivery</:item>
              <:item for="contract-end">How it ends</:item>
              <.prose>
                <h3 id="contract-price">Price</h3>
                <p>You pay 40 euros a month, on the first day. The price stays the same for a year.</p>
                <p>We tell you two months before it changes. You can then end the contract at once.</p>
                <p>Friends you bring in get their first month free, and so do you.</p>
                <h3 id="contract-delivery">Delivery</h3>
                <p>We bring the box every Thursday between 8 and 12. Nobody at home? It waits at the shop for a week.</p>
                <p>Tell us by Tuesday when you are away. That week costs nothing.</p>
                <h3 id="contract-end">How it ends</h3>
                <p>Write to us one month before. You keep the box you paid for.</p>
                <p>We send the last bill on the day it ends. Money you paid too much comes back in a week.</p>
              </.prose>
            </.toc>
          </div>
          """

  example :html,
          "Text that comes as HTML",
          "Such as Markdown that you made into HTML. The list is read from its headings.",
          ~S"""
          <.toc>
            <:item
              :for={[id, title] <- Regex.scan(~r{<h3 id="(.+?)">(.+?)</h3>}, @html, capture: :all_but_first)}
              for={id}
            >
              {Phoenix.HTML.raw(title)}
            </:item>
            <.prose>{Phoenix.HTML.raw(@html)}</.prose>
          </.toc>
          """

  @keyboard [
    {"Tab", "Goes to the next link."},
    {"Enter", "Jumps to the heading. On a phone it also opens and closes the row."}
  ]
  @accessibility [
    "It is a navigation with ordinary links, and works without JavaScript.",
    "The link of the part people read is announced as the current one.",
    "With reduced motion the mark jumps instead of sliding."
  ]

  @days "Count from the day the parcel arrived, not from the day of the order. In December we add two weeks, so a present can go back in January."
  @parcel "Put everything back in the box it came in, with the receipt. A box of your own is fine too, as long as nothing moves inside. Take off old labels first."
  @label "Print the label from the page of the order. No printer? Show the code at the counter of any post office and they print it for you. The label is free in every country we send to."
  @money "The money goes back to the card you paid with. We send it on the day the parcel reaches us, and your bank then needs up to five days. Gift cards get their balance back at once."

  @html """
  <h3 id="shorter">Shorter forms</h3><p>An order now takes one page. Address and payment are side by side.</p>
  <h3 id="find-orders">Search &amp; filters</h3><p>Search finds an order by the name of the customer too.</p>
  <h3 id="fixed">Fixed</h3><p>The total was one cent off in Norway.</p>
  """

  def init(socket) do
    assign(socket,
      html: @html,
      parts: [
        part("What you can return", [@days, @parcel, @days, @parcel]),
        part("Pack the parcel", [@parcel, @label, @parcel]),
        part("Print the label", [@label, @parcel, @label, @days]),
        part("When the money arrives, and on which card", [@money, @days, @money]),
        part("Something arrived broken", [@label, @money]),
        part("Questions", ["Write to help@acme.test."])
      ]
    )
  end

  def handle_event("add-part", _params, socket),
    do:
      {:noreply,
       update(socket, :parts, &(&1 ++ [part("Shops near you", ["Turin, Oslo and Porto."])]))}

  defp part(title, text),
    do: %{
      id: title |> String.downcase() |> String.replace(~r/\W+/, "-"),
      title: title,
      text: text
    }
end
