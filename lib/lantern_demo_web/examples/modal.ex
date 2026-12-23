defmodule LanternDemoWeb.Examples.Modal do
  @moduledoc false
  use LanternDemoWeb.Site.Example, stage: "row"

  example :form,
          "A short form",
          "The server checks the name and closes the window when it is saved.",
          ~S"""
          <span>Project: <strong>{@name}</strong></span>
          <.button phx-click={LanternUI.open_dialog("rename")}>Rename</.button>

          <.modal id="rename" title="Rename the project">
            <form id="rename-form" phx-submit="rename">
              <.stack>
                <.input id="new-name" name="name" label="New name" value={@name} errors={@errors} />
                <div class="row end">
                  <.button phx-click={LanternUI.close_dialog("rename")}>Cancel</.button>
                  <.button type="submit" variant="solid">Rename</.button>
                </div>
              </.stack>
            </form>
          </.modal>
          """

  example :top, "At the top", "For content that changes height, such as search results.", ~S"""
  <.button phx-click={LanternUI.open_dialog("whats-new")}>What is new</.button>
  <.modal id="whats-new" title="New this week" placement="top">
    <ul>
      <li>Export orders to CSV</li>
      <li>Invite people by link</li>
    </ul>
  </.modal>
  """

  example :locked,
          "Must be answered",
          "Escape and a click outside do nothing. Use it rarely.",
          ~S"""
          <.button phx-click={LanternUI.open_dialog("terms")}>Open</.button>
          <.modal id="terms" title="The terms have changed" prevent_closing>
            <div class="row end">
              <.button variant="solid" phx-click={JS.push("accept") |> LanternUI.close_dialog("terms")}>Accept</.button>
            </div>
          </.modal>
          """

  example :footer,
          "Buttons that stay",
          "The content scrolls, the buttons do not. On a phone the main one is on top.",
          ~S"""
          <.button phx-click={LanternUI.open_dialog("invite")}>Invite people</.button>
          <.modal id="invite" title="Invite people" size="lg">
            <:description>They get an email with a link that works for a week.</:description>
            <form id="invite-form" phx-submit={LanternUI.close_dialog("invite")}>
              <.input id="invite-email" type="email" name="email" value="" label="Email" />
            </form>
            <:footer>
              <.button phx-click={LanternUI.close_dialog("invite")}>Cancel</.button>
              <.button variant="solid" form="invite-form">Invite</.button>
            </:footer>
          </.modal>
          """

  @keyboard [
    {["Tab"], "Move inside the window. The focus does not leave it."},
    {["Esc"], "Close it. The focus goes back to the button that opened it."}
  ]

  def init(socket), do: assign(socket, name: "Website", errors: [])

  def handle_event("rename", %{"name" => name}, socket) do
    case String.trim(name) do
      "" ->
        {:noreply, assign(socket, errors: ["can't be blank"])}

      name ->
        {:noreply, socket |> assign(name: name, errors: []) |> LanternUI.close_dialog("rename")}
    end
  end
end
