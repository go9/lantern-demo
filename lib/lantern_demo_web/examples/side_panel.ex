defmodule LanternDemoWeb.Examples.SidePanel do
  @moduledoc false
  use LanternDemoWeb.Site.Example

  example :properties,
          "Properties of a ticket",
          "It takes its place beside the text. The button says if it is open.",
          ~S"""
          <div style="display: flex; justify-content: space-between; margin-bottom: 8px">
            <strong>Export times out</strong>
            <.button
              size="icon-sm"
              variant="outline"
              label="Properties"
              pressed={@open}
              aria-controls="ticket-panel"
              phx-click="toggle"
            >
              <.icon name="view-columns" />
            </.button>
          </div>
          <div style="display: flex; flex-wrap: wrap; gap: 16px">
            <p style="flex: 1 1 14rem">Large exports stop after 30 seconds. Smaller ones work.</p>
            <.side_panel id="ticket-panel" open={@open} aria-label="Properties">
              <.side_panel_section title="Properties">
                <.description_list layout="dense">
                  <:item label="Status"><.status_glyph status="in_progress" /> In progress</:item>
                  <:item label="Priority"><.priority_glyph priority="high" /> High</:item>
                </.description_list>
              </.side_panel_section>
              <.side_panel_section title="People">
                <.description_list layout="dense">
                  <:item label="Owner">Priya Shah</:item>
                </.description_list>
              </.side_panel_section>
            </.side_panel>
          </div>
          """

  example :form, "Fields", "A panel can hold the fields that people change most.", ~S"""
  <.side_panel id="fields-panel" aria-label="Edit the ticket">
    <.side_panel_section>
      <.select id="panel-status" name="status" label="Status" value="todo" options={~w(todo done)} />
    </.side_panel_section>
    <.side_panel_section title="Notify">
      <.switch id="panel-notify" name="notify" label="Tell the owner" checked />
    </.side_panel_section>
  </.side_panel>
  """

  example :remember,
          "Remember the choice",
          "Close it and load the page again: the browser kept it, without the server.",
          ~S"""
          <div style="display: flex; flex-wrap: wrap; gap: 16px" data-lantern-persist="demo-help">
            <.button size="sm" data-lantern-persist-toggle aria-expanded="true">Help</.button>
            <div data-lantern-persist-panel>
              <.side_panel id="help-panel" aria-label="Help">
                <.side_panel_section title="Help">
                  Drag a file onto the page to import it.
                </.side_panel_section>
              </.side_panel>
            </div>
          </div>
          """

  @accessibility [
    "The panel is a landmark, so aria-label is needed.",
    "Focus stays on the button when the panel opens. Nothing else on the page is blocked."
  ]

  def init(socket), do: assign(socket, open: true)
  def handle_event("toggle", _params, socket), do: {:noreply, update(socket, :open, &(!&1))}
end
