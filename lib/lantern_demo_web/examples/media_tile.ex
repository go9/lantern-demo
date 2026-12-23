defmodule LanternDemoWeb.Examples.MediaTile do
  @moduledoc false
  use LanternDemoWeb.Site.Example

  example :links,
          "A shop",
          "The whole tile is one link, and the button over the picture still works.",
          ~S"""
          <.media_tile_grid min="8rem">
            <.media_tile
              :for={{id, name, price} <- @products}
              image_src={"/pictures/#{id}.svg"}
              image_alt={name}
              aspect_ratio="1/1"
              navigate={"/components/price-cell?product=#{id}"}
            >
              <:overlay>
                <.button size="icon-sm" label={"Save #{name}"} phx-click="save"><.icon name="bookmark" /></.button>
              </:overlay>
              <:caption>
                <strong>{name}</strong>
                <span>{price}</span>
              </:caption>
            </.media_tile>
          </.media_tile_grid>
          """

  example :select,
          "Choose some",
          "Each tile is a checkbox. The server keeps what is chosen.",
          ~S"""
          <.media_tile_grid min="8rem">
            <.media_tile
              :for={{id, name, _price} <- @products}
              id={id}
              image_src={"/pictures/#{id}.svg"}
              image_alt={name}
              aspect_ratio="1/1"
              selectable
              selected={id in @selected}
              on_select="select"
            />
          </.media_tile_grid>
          <p aria-live="polite">{length(@selected)} chosen</p>
          """

  example :parts,
          "Without a picture",
          "A strip on top, a quiet one at the end, and the same space.",
          ~S"""
          <.media_tile_grid min="8rem">
            <.media_tile aspect_ratio="1/1">
              <:banner><.badge size="sm" color="warning">Photo missing</.badge></:banner>
              <:caption><strong>Teapot</strong></:caption>
              <:footer>Added today</:footer>
            </.media_tile>
            <.media_tile image_src="/pictures/vase.svg" image_alt="Green vase" aspect_ratio="1/1">
              <:caption><strong>Vase</strong></:caption>
              <:footer>3 in stock</:footer>
            </.media_tile>
          </.media_tile_grid>
          """

  @keyboard [
    {"Tab", "Goes to a tile, and to the buttons on it."},
    {"Enter", "Opens a tile that is a link."},
    {"Space", "Chooses a tile that is a checkbox."}
  ]
  @accessibility ["image_alt names the picture, the link and the checkbox. Always write it."]

  def init(socket) do
    assign(socket,
      products: [
        {"mug", "Blue mug", "$18"},
        {"bowl", "Soup bowl", "$24"},
        {"vase", "Green vase", "$46"},
        {"plate", "Dinner plate", "$21"}
      ],
      selected: ["bowl"]
    )
  end

  def handle_event("select", %{"id" => id, "selected" => selected?}, socket) do
    {:noreply,
     update(socket, :selected, &if(selected?, do: [id | &1], else: List.delete(&1, id)))}
  end

  def handle_event("save", _params, socket),
    do: {:noreply, LanternUI.send_toast(socket, :info, "Saved for later.")}
end
