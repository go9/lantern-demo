defmodule LanternDemoWeb.Examples.PageLayout do
  @moduledoc false
  use LanternDemoWeb.Site.Example

  example :detail,
          "A page with a side",
          "Sections on the left, facts on the right. On a phone the facts go under the sections.",
          ~S"""
          <.detail_layout>
            <.page_section id="notes" title="Notes" description="Only your team reads these.">
              <:actions><.button size="sm" phx-click="add">Add a note</.button></:actions>
              <.list_row :for={note <- @notes} title={note} />
            </.page_section>
            <:rail>
              <.page_section id="details" title="Details">
                <.description_list layout="dense">
                  <:item label="Owner">Priya Shah</:item>
                  <:item label="Due">Friday</:item>
                </.description_list>
              </.page_section>
            </:rail>
          </.detail_layout>
          """

  example :toolbar,
          "Controls over a list",
          "For a list that is not a data table, which has its own. Type to filter.",
          ~S"""
          <.index_toolbar>
            <:search>
              <form id="filter" phx-change="search" phx-submit="search">
                <.input id="project-q" name="q" type="search" size="sm" value={@q} aria-label="Search projects" />
              </form>
            </:search>
            <:actions><.button size="sm" phx-click="export">Export</.button></:actions>
          </.index_toolbar>
          <.list_row :for={name <- @projects} title={name} />
          """

  example :narrow,
          "The width of a form",
          "narrow is for a form. There are also default, wide and full.",
          ~S"""
          <.page_container width="narrow">
            <.page_section id="new-project" title="New project">
              <.input id="project-name" name="name" label="Name" />
              <.button variant="solid" phx-click="create">Create the project</.button>
            </.page_section>
          </.page_container>
          """

  @projects ~w(Checkout Payments Search)

  @accessibility [
    "A section with an id is a landmark with the name of its heading.",
    "The heading of a section is an h3. The page's own title, the h1, comes from page_shell."
  ]

  def init(socket), do: assign(socket, notes: ["Ask for the invoice"], q: "", projects: @projects)

  def handle_event("add", _params, socket),
    do: {:noreply, update(socket, :notes, &(&1 ++ ["Note #{length(&1) + 1}"]))}

  def handle_event("search", %{"q" => q}, socket) do
    found = Enum.filter(@projects, &String.contains?(String.downcase(&1), String.downcase(q)))
    {:noreply, assign(socket, q: q, projects: found)}
  end

  def handle_event(event, _params, socket),
    do: {:noreply, LanternUI.send_toast(socket, :info, "The server got #{event}.")}
end
