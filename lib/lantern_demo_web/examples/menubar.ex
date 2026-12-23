defmodule LanternDemoWeb.Examples.Menubar do
  @moduledoc false
  use LanternDemoWeb.Site.Example, stage: "row"

  example :editor,
          "A text editor",
          "One menu per group of commands. An item that is not possible now stays in view, dimmed.",
          ~S"""
          <.menubar id="editor-menu" label="Document">
            <.menubar_menu id="file-menu" label="File">
              <.menu_item phx-click="run" phx-value-command="New">New</.menu_item>
              <.menu_item phx-click="run" phx-value-command="Duplicate">Duplicate</.menu_item>
              <.menu_separator />
              <.menu_item color="danger" phx-click="run" phx-value-command="Delete">Delete</.menu_item>
            </.menubar_menu>
            <.menubar_menu id="edit-menu" label="Edit">
              <.menu_item phx-click="undo" disabled={@last == nil}>Undo {@last}</.menu_item>
            </.menubar_menu>
          </.menubar>
          <span>{if @last, do: "Last command: #{@last}", else: "Nothing done yet"}</span>
          """

  example :links, "Links", "An item that goes somewhere is a link.", ~S"""
  <.menubar id="site-menu" label="Site">
    <.menubar_menu id="help-menu" label="Help">
      <.menu_item navigate="/components">All components</.menu_item>
      <.menu_item href="https://hexdocs.pm/lantern_ui">HexDocs</.menu_item>
    </.menubar_menu>
    <.menubar_menu id="blocks-menu" label="Blocks">
      <.menu_item navigate="/blocks/dashboard">Dashboard</.menu_item>
      <.menu_item navigate="/blocks/list">List</.menu_item>
    </.menubar_menu>
  </.menubar>
  """

  example :icons, "Icons, and a menu that is off", "The arrow keys skip a disabled menu.", ~S"""
  <.menubar id="image-menu" label="Image">
    <.menubar_menu id="image-file" label="File">
      <.menu_item phx-click="download"><.icon name="arrow-down-tray" /> Download</.menu_item>
      <.menu_item phx-click="print"><.icon name="printer" /> Print</.menu_item>
    </.menubar_menu>
    <.menubar_menu id="image-crop" label="Crop" disabled>
      <.menu_item phx-click="square">Square</.menu_item>
    </.menubar_menu>
  </.menubar>
  """

  @keyboard [
    {["Tab"], "Go to the row, and out of it. It is one stop."},
    {["←", "→"], "Go to the menu beside this one."},
    {["↓", "Enter"], "Open the menu, or go to the next item."},
    {["Home", "End"], "Go to the first or the last one."},
    {["Esc"], "Close the menu and go back to the row."}
  ]
  @accessibility ["For one list of actions, a dropdown is simpler to use."]

  def init(socket), do: assign(socket, last: nil)

  def handle_event("run", %{"command" => command}, socket),
    do: {:noreply, assign(socket, last: command)}

  def handle_event("undo", _params, socket), do: {:noreply, assign(socket, last: nil)}
end
