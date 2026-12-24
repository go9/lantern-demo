defmodule LanternDemoWeb.Examples.Rise do
  @moduledoc false
  use LanternDemoWeb.Site.Example

  example :group,
          "A group of cards",
          "Scroll until they come up from below. Each one is a little later than the one before.",
          ~S"""
          <.media_tile_grid min="12rem">
            <.rise :for={{{id, name}, n} <- Enum.with_index(@products)} order={rem(n, 3)}>
              <.media_tile image_src={"/pictures/#{id}.svg"} image_alt={name} aspect_ratio="4/3">
                <:caption>{name}</:caption>
              </.media_tile>
            </.rise>
          </.media_tile_grid>
          """

  example :sections,
          "Parts of a page",
          "Each part on its own, without an order.",
          ~S"""
          <div>
            <.rise :for={{title, text} <- @parts}>
              <h2>{title}</h2>
              <p>{text}</p>
            </.rise>
          </div>
          """

  example :links,
          "Links in a row",
          "What comes in works at once: a click does not wait for the movement.",
          ~S"""
          <.media_tile_grid min="9rem">
            <.rise :for={{name, n} <- Enum.with_index(["Orders", "Invoices", "Customers"])} order={n}>
              <.button href="#" variant="outline">{name}</.button>
            </.rise>
          </.media_tile_grid>
          """

  @accessibility [
    "The content is there from the start for the keyboard and a screen reader.",
    "With less motion, and in a browser that cannot tie motion to scrolling, nothing rises."
  ]

  def init(socket) do
    assign(socket,
      parts: [
        {"Take orders", "From the counter, by phone and on the website."},
        {"Send invoices", "On the day the order leaves."},
        {"See what sells", "One page, every morning."}
      ],
      products: [
        {"mug", "Blue mug"},
        {"bowl", "Soup bowl"},
        {"vase", "Green vase"},
        {"plate", "Dinner plate"},
        {"app-inbox", "Inbox"},
        {"app-report", "Reports"}
      ]
    )
  end
end
