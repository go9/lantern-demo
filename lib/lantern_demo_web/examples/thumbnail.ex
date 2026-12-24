defmodule LanternDemoWeb.Examples.Thumbnail do
  @moduledoc false
  use LanternDemoWeb.Site.Example

  example :table,
          "In a table",
          "Point at a picture, or focus it, for a larger one. A row without a picture lines up too.",
          ~S"""
          <.table>
            <.table_head><:col>Product</:col><:col>In stock</:col></.table_head>
            <.table_body>
              <.table_row :for={{id, name, set, src, stock} <- @products}>
                <:cell>
                  <span class="lui-thumbnail-cell">
                    <.thumbnail id={"product-#{id}"} src={src} alt={name} size="sm" />
                    <span class="lui-thumbnail-cell-text">
                      <span>{name}</span>
                      <span class="lui-thumbnail-cell-sub">{set}</span>
                    </span>
                  </span>
                </:cell>
                <:cell>{stock}</:cell>
              </.table_row>
            </.table_body>
          </.table>
          """

  example :sizes, "Sizes", "Small for a table, medium for a list with more air.", ~S"""
  <div style="display: flex; flex-wrap: wrap; align-items: center; gap: 10px">
    <.thumbnail id="size-sm" src="/pictures/mug.svg" alt="Blue mug" size="sm" />
    <.thumbnail id="size-md" src="/pictures/mug.svg" alt="Blue mug" />
  </div>
  """

  example :broken,
          "No picture",
          "Nothing to show, and a file that is gone: both are an icon, never a broken image.",
          ~S"""
          <div style="display: flex; flex-wrap: wrap; align-items: center; gap: 10px">
            <.thumbnail id="empty" />
            <.thumbnail id="broken" src="/pictures/gone.svg" alt="Teapot" />
          </div>
          """

  @keyboard [
    {"Tab", "Goes to a picture and shows the larger one."},
    {"Escape", "Takes the larger one away."}
  ]
  @accessibility ["Write what the picture shows in alt. It is the name of the button."]

  def init(socket) do
    assign(socket,
      products: [
        {1, "Blue mug", "Morning set", "/pictures/mug.svg", 24},
        {2, "Soup bowl", "Evening set", "/pictures/bowl.svg", 8},
        {3, "Teapot", "Morning set", nil, 0}
      ]
    )
  end
end
