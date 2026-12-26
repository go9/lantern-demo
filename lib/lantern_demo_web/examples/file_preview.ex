defmodule LanternDemoWeb.Examples.FilePreview do
  @moduledoc false
  use LanternDemoWeb.Site.Example

  example :picture, "Picture", "The end of the name says what a file is.", ~S"""
  <.file_preview name="inbox.svg" src="/pictures/app-inbox.svg" />
  """

  example :csv,
          "Table",
          "A CSV file with its titles, and its first 100 rows. Give it the start of the file.",
          ~S"""
          <.file_preview name="prices.csv" text={@prices} />
          """

  example :markdown, "Markdown", "Your app makes the HTML, here with MDEx.", ~S"""
  <.file_preview name="returns.md">{Phoenix.HTML.raw(@returns)}</.file_preview>
  """

  example :pdf, "PDF", "The first page, in the viewer of the browser.", ~S"""
  <.file_preview name="catalogue.pdf" src="/pictures/catalogue.pdf" />
  """

  example :text, "Text", "Code, logs and notes are shown as they are.", ~S"""
  <.file_preview name="deploy.yml" text={@config} />
  """

  example :none,
          "No preview",
          "Every other kind says so. Put a button to download beside it.",
          ~S"""
          <.file_preview name="backup.zip" />
          """

  @accessibility [
    "The preview is a region with the name of the file.",
    "A browser without a viewer for PDFs says that there is no preview."
  ]

  def init(socket) do
    assign(socket,
      prices:
        "Item,Price,Note\nTent,240.00,\"For two, with a porch\"\nStove,45.50,\nLamp,18.00,Batteries included",
      returns:
        MDEx.to_html!("""
        # Returns

        Send it back within **30 days**.

        - Unused
        - With the receipt
        """),
      config: "app: website\nregion: fra\nservices:\n  web: 2\n  worker: 1\n"
    )
  end
end
