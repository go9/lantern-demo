defmodule LanternDemoWeb.Site.Shell do
  @moduledoc """
  The two frames of the site. `shell/1` is Lantern's own app shell, around everything under
  Components. `landing/1` is the top bar of the home page.

  The sidebar's open groups travel in the `nav` cookie, written by `site.js`. A full page load
  reads it from the request and a live navigation gets it as a connect param.
  """
  use Phoenix.Component
  use LanternUI

  alias LanternDemoWeb.Site.{Catalog, Search}

  @github "https://github.com/go9/lantern-ui"
  @icons %{
    "Actions" => "cursor-arrow-rays",
    "Forms" => "pencil-square",
    "Dates" => "calendar",
    "Lists and records" => "view-columns",
    "Charts and activity" => "chart-bar",
    "Status and feedback" => "check-circle",
    "Overlays" => "window",
    "Navigation and layout" => "map-pin",
    "Chat and theme" => "photo",
    "Agent" => "sparkles",
    "Guides" => "information-circle",
    "Blocks" => "document",
    "Tools" => "folder"
  }

  @doc "The session of the live sessions that use `shell/1`."
  def session(conn), do: %{"nav" => conn.cookies["nav"]}

  def on_mount(:default, _params, session, socket) do
    nav = Phoenix.LiveView.get_connect_params(socket)["nav"] || session["nav"] || ""
    {:cont, assign(socket, open_groups: String.split(nav, "."))}
  end

  attr :current, :string, required: true, doc: "Path of the page, to mark it in the sidebar."
  attr :open_groups, :list, required: true, doc: "Names of the sidebar groups that are open."
  attr :look, :string, default: nil, doc: "Look of the agent pages, kept from one to the next."
  slot :inner_block, required: true

  def shell(assigns) do
    assigns = assign(assigns, github: @github, groups: Catalog.sidebar())

    ~H"""
    <a class="skip" href="#main">Skip to content</a>
    <.app_shell id="site">
      <:brand><.brand /></:brand>
      <:actions><.search_button /><.theme_button /></:actions>
      <:sidebar>
        <nav aria-label="Components">
          <.nav_item
            label="Overview"
            icon="squares-2x2"
            navigate="/components"
            active={@current == "/components"}
          />
          <.nav_item
            :for={{group, entries} <- @groups}
            label={group}
            icon={group_icon(group)}
            active={Enum.any?(entries, &(&1.path == @current))}
            expanded={String.replace(group, ~r/\W+/, "-") in @open_groups or Enum.any?(entries, &(&1.path == @current))}
          >
            <:subnav>
              <.nav_item
                :for={entry <- entries}
                label={entry.name}
                active={entry.path == @current}
                {link_to(entry.path <> look(group, @look))}
              />
            </:subnav>
          </.nav_item>
        </nav>
      </:sidebar>
      <:sidebar_footer>
        <.nav_link label="Changelog" href={"#{@github}/blob/main/CHANGELOG.md"} />
        <.nav_link label="GitHub" href={@github} />
        <.nav_link label="Hex" href="https://hex.pm/packages/lantern_ui" />
      </:sidebar_footer>
      <div id="main" tabindex="-1">{render_slot(@inner_block)}</div>
    </.app_shell>
    <.live_component module={Search} id="site-search" />
    """
  end

  slot :inner_block, required: true

  def landing(assigns) do
    assigns = assign(assigns, github: @github)

    ~H"""
    <a class="skip" href="#main">Skip to content</a>
    <header class="top">
      <.brand />
      <nav aria-label="Site"><.link navigate="/components">Components</.link></nav>
      <.search_button /><.theme_button />
    </header>
    <main id="main" tabindex="-1">{render_slot(@inner_block)}</main>
    <footer>
      <.link href={"#{@github}/blob/main/CHANGELOG.md"}>Changelog</.link>
      <.link href={@github}>GitHub</.link>
      <.link href="https://hex.pm/packages/lantern_ui">Hex</.link>
    </footer>
    <.live_component module={Search} id="site-search" />
    """
  end

  @doc "All pages but the tools share one live session. A tool is a normal page load."
  def link_to(path) when path in ["/db", "/storage", "/livecode"], do: %{href: path}
  def link_to(path), do: %{navigate: path}

  defp look("Agent", look) when is_binary(look), do: "?look=#{look}"
  defp look(_group, _look), do: ""

  defp group_icon(group), do: Map.fetch!(@icons, group)

  defp brand(assigns) do
    ~H"""
    <.link href="/" class="brand">
      <%!-- The same drawing as favicon.svg, in the colors of the theme. --%>
      <svg viewBox="0 0 48 48" width="20" height="20" aria-hidden="true">
        <path
          d="M6 6v24a12 12 0 0 0 12 12h24"
          fill="none"
          stroke="currentColor"
          stroke-width="12"
          stroke-linecap="round"
        />
        <circle cx="33" cy="15" r="15" fill="var(--lantern-accent)" />
      </svg>
      Lantern
    </.link>
    """
  end

  defp search_button(assigns) do
    ~H"""
    <.button phx-click={LanternUI.open_dialog("search")}><.icon name="magnifying-glass" /> Search</.button>
    """
  end

  defp theme_button(assigns) do
    ~H"""
    <.button variant="ghost" data-theme-toggle>
      Theme<span class="lui-sr-only on-light">: light</span><span class="lui-sr-only on-dark">: dark</span>
    </.button>
    """
  end
end
