defmodule LanternDemoWeb.Examples.Gallery do
  @moduledoc false
  use LanternDemoWeb.Site.Example

  example :screens,
          "Screenshots",
          "The next ones stand behind. Press one to bring it forward, and press it again to see it large.",
          ~S"""
          <.gallery label="Screenshots of Tidemark">
            <:image :for={{id, alt, caption} <- @screens} src={"/pictures/app-#{id}.svg"} alt={alt}>
              {caption}
            </:image>
          </.gallery>
          """

  example :one,
          "One picture",
          "It stands alone, on a stage as wide as the page, and still opens large.",
          ~S"""
          <.gallery label="Screenshot of Tidemark">
            <:image src="/pictures/app-report.svg" alt="Answers per day" />
          </.gallery>
          """

  example :two,
          "Two, without words",
          "Leave the caption out when the picture says it all.",
          ~S"""
          <.gallery label="Tidemark on two screens">
            <:image src="/pictures/app-inbox.svg" alt="A list of six messages" />
            <:image src="/pictures/app-phone.svg" alt="Three messages on a phone" />
          </.gallery>
          """

  example :dialog,
          "In a dialog",
          "Escape closes the large picture first, and the dialog after that.",
          ~S"""
          <.button phx-click={LanternUI.open("tour")}>See the screenshots</.button>
          <.modal id="tour" title="Tidemark" size="xl">
            <.gallery label="Screenshots of Tidemark">
              <:image src="/pictures/app-inbox.svg" alt="A list of six messages">
                Every question in one inbox
              </:image>
              <:image src="/pictures/app-report.svg" alt="Answers per day as bars">
                How fast people get an answer
              </:image>
            </.gallery>
          </.modal>
          """

  @keyboard [
    {"Tab", "Goes to each picture and brings it forward."},
    {"Left, Right", "The picture before or after."},
    {"Enter", "Opens the picture large."},
    {"Escape", "Closes the large picture. The focus is back on the picture in the row."}
  ]
  @accessibility [
    "alt says what is in the picture. The caption is for everyone, so it says something else.",
    "Without a script each picture is a link to its file.",
    "Nothing moves by itself. With less motion the pictures stand flat beside each other."
  ]

  def init(socket) do
    assign(socket,
      screens: [
        {"inbox", "A list of six messages", "Every question in one inbox"},
        {"phone", "Three messages on a phone", "The same inbox on a phone"},
        {"invoice", "An invoice with three lines", "Invoices send themselves"},
        {"report", "Answers per day as bars", "How fast people get an answer"}
      ]
    )
  end
end
