defmodule LanternDemoWeb.Examples.Tilt do
  @moduledoc false
  use LanternDemoWeb.Site.Example

  example :tiles,
          "Cards that are links",
          "Move the pointer over one. It leans, and its edge catches light.",
          ~S"""
          <.media_tile_grid min="12rem">
            <.tilt :for={{id, name, price} <- @products}>
              <.media_tile
                image_src={"/pictures/#{id}.svg"}
                image_alt={name}
                aspect_ratio="4/3"
                navigate={"/components/price-cell?product=#{id}"}
              >
                <:caption>
                  <strong>{name}</strong>
                  <span>{price}</span>
                </:caption>
              </.media_tile>
            </.tilt>
          </.media_tile_grid>
          """

  example :card,
          "A person",
          "Any one card can be inside.",
          ~S"""
          <.tilt style="max-width: 20rem">
            <.card>
              <.avatar size="lg" initials="PS" />
              <p><strong>Priya Shah</strong></p>
              <p>Runs the shop in Harbor Street</p>
            </.card>
          </.tilt>
          """

  example :picture,
          "A picture alone",
          "The light at the edge follows the pointer around the picture.",
          ~S"""
          <.tilt style="max-width: 20rem">
            <.media_tile image_src="/pictures/app-report.svg" image_alt="Answers per day as bars" aspect_ratio="16/10" />
          </.tilt>
          """

  @accessibility [
    "It changes nothing for the keyboard or a screen reader: the card inside does the work.",
    "On a touch screen, and with less motion, the card stands still."
  ]

  def init(socket) do
    assign(socket,
      products: [
        {"mug", "Blue mug", "$18"},
        {"bowl", "Soup bowl", "$24"},
        {"vase", "Green vase", "$46"}
      ]
    )
  end
end
