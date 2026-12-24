defmodule LanternDemoWeb.Examples.TopShell do
  @moduledoc false
  use LanternDemoWeb.Site.Example, framed: [:shell, :tools]

  example :shell,
          "Links in a bar",
          "For an app with a few sections. Try it: on a phone the links are behind a menu button.",
          ~S"""
          <.top_shell id="recipes">
            <:brand><strong>Acme</strong></:brand>
            <:nav>
              <.top_nav_item
                :for={section <- ~w(Recipes Menus Shopping)}
                label={section}
                href="#"
                active={section == @section}
                phx-click="section"
                phx-value-name={section}
              />
            </:nav>
            <:search><.command_trigger target="find" label="Search recipes" /></:search>
            <:actions><.button size="sm" phx-click="new-recipe">New recipe</.button></:actions>
            <h2>{@section}</h2>
          </.top_shell>
          <.command id="find" label="Search recipes" on_select="open-recipe">
            <.command_item :for={recipe <- ["Tomato soup", "Pancakes", "Flatbread"]} value={recipe}>
              {recipe}
            </.command_item>
          </.command>
          """

  example :tools,
          "A second row",
          "The bar and the row under it stay while the page scrolls.",
          ~S"""
          <.top_shell id="orders" width="full">
            <:brand><strong>Acme</strong></:brand>
            <:nav>
              <.top_nav_item label="Orders" icon="inbox" href="#" active />
              <.top_nav_item label="Reports" icon="chart-bar" href="#" />
            </:nav>
            <:subheader>
              <.button size="sm">This week</.button>
              <.button size="sm" variant="ghost">All orders</.button>
            </:subheader>
            <.card :for={n <- 1041..1048} title={"Order #{n}"} style="margin-bottom: 12px">Packed</.card>
          </.top_shell>
          """

  example :trigger, "Search button", "It opens a command palette, by click or by its key.", ~S"""
  <div style="display: flex; flex-wrap: wrap; align-items: center; gap: 10px">
    <.command_trigger target="anything" label="Find anything" />
    <.command_trigger target="anything" shortcut={nil} />
  </div>
  <.command id="anything" label="Find anything" hotkey={nil} on_select="open-recipe">
    <.command_item value="soup">Tomato soup</.command_item>
    <.command_item value="orders">Orders of this week</.command_item>
  </.command>
  """

  @keyboard [
    {"Tab", "Goes through the links, the search and the actions."},
    {"⌘K or Ctrl K", "Opens the search."},
    {"Escape", "Closes the menu on a narrow screen."}
  ]
  @accessibility [
    "The links are a navigation and the page is the main landmark.",
    "Link to main_id from a skip link at the top of your layout."
  ]

  def init(socket), do: assign(socket, section: "Recipes")

  def handle_event("section", %{"name" => name}, socket),
    do: {:noreply, assign(socket, section: name)}
end
