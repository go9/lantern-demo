defmodule LanternDemoWeb.Examples.PageLayout do
  @moduledoc false
  use LanternDemoWeb.Site.Example, framed: [:auth]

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

  example :logo,
          "With a logo",
          "At the top of a page about one app, team or person.",
          ~S"""
          <.page_section size="lg" title="Lantern" description="Parts for the pages of an app.">
            <:leading><.avatar flush><img src="/logo.svg" alt="" /></.avatar></:leading>
            <:actions><.button size="sm" href="https://github.com/go9/lantern-ui">Open the code</.button></:actions>
          </.page_section>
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

  example :short,
          "Many short lists",
          "Small sections with a grey label, a count and one action.",
          ~S"""
          <.page_section id="waiting" size="sm" title="Waiting for you" count={length(@notes)}>
            <:actions>
              <.button size="xs" variant="ghost" phx-click="add"><.icon name="plus" /> New</.button>
            </:actions>
            <.list_row :for={note <- @notes} title={note} />
          </.page_section>
          <.page_section id="running" size="sm" title="Running" count={1}>
            <.list_row title="Nightly import" />
          </.page_section>
          """

  example :auth,
          "Without the app around it",
          "For signing in, an invitation or the first steps. The example runs in its own frame.",
          ~S"""
          <.auth_shell title="Create your team" description="A team holds your projects and people.">
            <:logo><.avatar shape="square" initials="A" /></:logo>
            <form id="new-team" phx-submit="team">
              <.stack>
                <.input id="team-name" name="name" label="Name" />
                <.input id="team-address" name="slug" label="Address">
                  <:inner_prefix>acme.example/</:inner_prefix>
                </.input>
                <.button variant="solid">Create the team</.button>
              </.stack>
            </form>
            <:footer>
              Signed in as priya@example.com. <a href="#">Log out</a>
            </:footer>
          </.auth_shell>
          """

  @projects ~w(Checkout Payments Search)

  @accessibility [
    "auth_shell is the page's main landmark and has its h1.",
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

  def handle_event("team", _params, socket),
    do: {:noreply, LanternUI.send_toast(socket, :success, "Team created.")}
end
