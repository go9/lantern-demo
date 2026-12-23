defmodule LanternDemoWeb.Examples.Modal do
  @moduledoc false
  use LanternDemoWeb.Site.Example, stage: "row"

  example :form,
          "A short form",
          "The server checks the name and closes the window when it is saved.",
          ~S"""
          <span>Project: <strong>{@name}</strong></span>
          <.button phx-click={LanternUI.open_dialog("rename")}>Rename</.button>

          <.modal id="rename" aria_labelledby="rename-title">
            <form id="rename-form" phx-submit="rename">
              <.stack>
                <h3 id="rename-title">Rename the project</h3>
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
  <.modal id="whats-new" placement="top" aria_labelledby="new-title">
    <h3 id="new-title">New this week</h3>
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
          <.modal id="terms" prevent_closing hide_close_button aria_labelledby="terms-title">
            <.stack>
              <h3 id="terms-title">The terms have changed</h3>
              <div class="row end">
                <.button variant="solid" phx-click={JS.push("accept") |> LanternUI.close_dialog("terms")}>Accept</.button>
              </div>
            </.stack>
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
