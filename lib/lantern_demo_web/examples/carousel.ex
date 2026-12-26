defmodule LanternDemoWeb.Examples.Carousel do
  @moduledoc false
  use LanternDemoWeb.Site.Example

  example :links,
          "Related products",
          "Cards that are links. The next one shows at the edge, so people see there is more.",
          ~S"""
          <.carousel label="Related products" min="14rem">
            <:heading><h3>Goes well with this</h3></:heading>
            <:item :for={{id, name, price} <- @products}>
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
            </:item>
          </.carousel>
          """

  example :play,
          "It goes on by itself",
          "For a few large slides. Point at it, touch it or go into it with Tab, and it waits. A mark goes to its slide.",
          ~S"""
          <.carousel label="From the workshop" min="60rem" autoplay={5}>
            <:heading><h3>From the workshop</h3></:heading>
            <:item :for={{id, name, price} <- @products}>
              <.media_tile image_src={"/pictures/#{id}.svg"} image_alt={name} aspect_ratio="3/1">
                <:caption>
                  <strong>{name}</strong>
                  <span>{price}</span>
                </:caption>
              </.media_tile>
            </:item>
          </.carousel>
          """

  example :text,
          "Text only",
          "Nothing in the cards takes the focus, so the row does, and the arrow keys move it.",
          ~S"""
          <.carousel label="What customers say" min="18rem">
            <:item :for={{quote, name} <- @quotes}>
              <.card>
                <p>{quote}</p>
                <p>{name}</p>
              </.card>
            </:item>
          </.carousel>
          """

  example :fits,
          "All in view",
          "When every card fits, they share the row and there are no buttons.",
          ~S"""
          <.carousel label="Recently seen" min="8rem">
            <:heading><h3>Recently seen</h3></:heading>
            <:item :for={{id, name, _price} <- Enum.take(@products, 2)}>
              <.media_tile image_src={"/pictures/#{id}.svg"} image_alt={name} aspect_ratio="4/3" />
            </:item>
          </.carousel>
          """

  @keyboard [
    {"Tab", "Goes to each link in the row and brings all of its card in view."},
    {"Enter, Space", "On a button: goes on, or back."},
    {"Left, Right", "One item back, or on."}
  ]
  @accessibility [
    "label says what is in the row. A screen reader reads it as a list.",
    "Nothing moves by itself without autoplay. With it there is a button that stops it.",
    "With less motion it stands still, and the row jumps instead of gliding."
  ]

  def init(socket) do
    assign(socket,
      products: [
        {"mug", "Blue mug", "$18"},
        {"bowl", "Soup bowl", "$24"},
        {"vase", "Green vase", "$46"},
        {"plate", "Dinner plate", "$21"}
      ],
      quotes: [
        {"The month closes in a day now. It used to take a week.", "Priya Shah"},
        {"New people find their way without a course.", "Tom Becker"},
        {"I stopped keeping my own list beside it.", "Lena Fischer"},
        {"Support answers before lunch.", "Omar Haddad"}
      ]
    )
  end
end
