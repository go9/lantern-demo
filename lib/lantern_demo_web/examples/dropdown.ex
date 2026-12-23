defmodule LanternDemoWeb.Examples.Dropdown do
  @moduledoc false
  use LanternDemoWeb.Site.Example, stage: "row"

  example :actions,
          "Actions",
          "The less used actions of a page. An item that is off stays in view, and can say why.",
          ~S"""
          <.dropdown id="project-actions" label="Actions">
            <.dropdown_button phx-click="rename">Rename</.dropdown_button>
            <.dropdown_button phx-click="duplicate">Duplicate</.dropdown_button>
            <.dropdown_button phx-click="transfer" disabled disabled_reason="Only owners can.">
              Transfer
            </.dropdown_button>
            <.dropdown_button phx-click="publish" disabled>Publish</.dropdown_button>
            <.dropdown_separator />
            <.dropdown_button color="danger" phx-click="archive">Archive</.dropdown_button>
          </.dropdown>
          """

  example :toggle,
          "Your own button",
          "Fill the toggle slot, for example with an icon button.",
          ~S"""
          <.dropdown id="file-actions" placement="bottom-end">
            <:toggle>
              <.button size="icon" variant="ghost" label="File actions">
                <.icon name="ellipsis-horizontal" />
              </.button>
            </:toggle>
            <.dropdown_header>report-q4.pdf</.dropdown_header>
            <.dropdown_button phx-click="download"><.icon name="arrow-down-tray" /> Download</.dropdown_button>
            <.dropdown_button phx-click="print"><.icon name="printer" /> Print</.dropdown_button>
          </.dropdown>
          """

  example :links,
          "Links",
          "An item that goes somewhere is a link, so it can open in a new tab.",
          ~S"""
          <.dropdown id="account" label="Priya Shah">
            <.dropdown_link navigate="/components">All components</.dropdown_link>
            <.dropdown_link href="https://hexdocs.pm/lantern_ui">HexDocs</.dropdown_link>
            <.dropdown_separator />
            <.dropdown_button phx-click="sign-out">Sign out</.dropdown_button>
          </.dropdown>
          """

  example :choice, "Pick one", "Radio items: one of them is on.", ~S"""
  <.dropdown id="sort" label={"Sort: #{@sort}"}>
    <.dropdown_button
      :for={sort <- ~w(Newest Oldest Name)}
      radio
      checked={sort == @sort}
      phx-click="sort"
      phx-value-by={sort}
    >
      {sort}
    </.dropdown_button>
  </.dropdown>
  """

  example :choices, "Pick more", "Check items that leave the list open.", ~S"""
  <.dropdown id="columns" label={"Columns (#{length(@columns)})"}>
    <.dropdown_button
      :for={column <- ~w(Customer Total Status)}
      checked={column in @columns}
      keep_open
      phx-click="column"
      phx-value-name={column}
    >
      {column}
    </.dropdown_button>
  </.dropdown>
  """

  @keyboard [
    {["Enter"], "Open the list, or run the marked item."},
    {["A–Z"], "Go to the item that starts with that letter."},
    {["↓"], "Open the list, or go to the next item."},
    {["↑"], "Go to the previous item."},
    {["Esc"], "Close the list and go back to the button."}
  ]

  def init(socket), do: assign(socket, sort: "Newest", columns: ~w(Customer Total))

  def handle_event("sort", %{"by" => sort}, socket), do: {:noreply, assign(socket, sort: sort)}

  def handle_event("column", %{"name" => name}, socket),
    do:
      {:noreply,
       update(socket, :columns, &if(name in &1, do: List.delete(&1, name), else: [name | &1]))}
end
