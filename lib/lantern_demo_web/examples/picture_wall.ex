defmodule LanternDemoWeb.Examples.PictureWall do
  @moduledoc false
  use LanternDemoWeb.Site.Example

  example :wall,
          "Behind the opening of a page",
          "Straight on the page, and fading out at its edges. Give it a height. People can stop it.",
          ~S"""
          <.picture_wall images={@images} style="height: 20rem" />
          """

  example :heading,
          "Beside a title",
          "The words stand next to it, not on it, so they stay easy to read.",
          ~S"""
          <.media_tile_grid min="16rem">
            <div>
              <h2>Made with Tidemark</h2>
              <p>Shops that show what they sell.</p>
            </div>
            <.picture_wall images={@images} rows={2} style="height: 14rem" />
          </.media_tile_grid>
          """

  example :row,
          "One row",
          "A low band, for the end of a page.",
          ~S"""
          <.picture_wall images={@images} rows={1} style="height: 10rem" />
          """

  @accessibility [
    "A screen reader skips the pictures. Show what matters again below, with names.",
    "The button stops it. With less motion it stands still, and there is no button."
  ]

  def init(socket) do
    assign(socket,
      images:
        ~w(/pictures/app-inbox.svg /pictures/mug.svg /pictures/app-report.svg /pictures/vase.svg /pictures/app-invoice.svg /pictures/bowl.svg)
    )
  end
end
