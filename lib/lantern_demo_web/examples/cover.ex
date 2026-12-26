defmodule LanternDemoWeb.Examples.Cover do
  @moduledoc false
  use LanternDemoWeb.Site.Example

  example :colors,
          "Without a picture",
          "Slow colors, made from the name. The same name always has the same ones.",
          ~S"""
          <.cover :for={name <- ["Harbor Books", "Tidemark", "Seedbank"]} name={name} />
          """

  example :picture,
          "With a picture",
          "It fills the strip, and moves a little slower than the page.",
          ~S"""
          <.cover name="Tidemark" image_src="/pictures/app-report.svg" aspect_ratio="3/1" />
          """

  example :profile,
          "The top of a profile",
          "The name and the photo come under it.",
          ~S"""
          <div>
            <.cover name="Priya Shah" aspect_ratio="6/1" />
            <.avatar size="lg" initials="PS" />
            <h2>Priya Shah</h2>
            <p>Runs the shop in Harbor Street</p>
          </div>
          """

  @accessibility [
    "A screen reader skips it. The name of the page is a heading under it.",
    "With less motion the colors stand still."
  ]
end
