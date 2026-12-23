defmodule LanternDemoWeb.Site.Shell do
  @moduledoc "The frame around every page: header, search and the list of components."
  use Phoenix.Component
  use LanternUI

  alias LanternDemoWeb.Site.{Catalog, Search}

  @github "https://github.com/go9/lantern-ui"

  attr :current, :string, required: true, doc: "Path of the page, to mark it in the navigation."

  attr :nav, :boolean,
    default: true,
    doc: "Show the component list beside the page on wide screens."

  slot :inner_block, required: true

  def shell(assigns) do
    assigns =
      assign(assigns, version: to_string(Application.spec(:lantern_ui, :vsn)), github: @github)

    ~H"""
    <a class="skip" href="#main">Skip to content</a>
    <header class="site-header">
      <.link href="/" class="brand"><.mark /> Lantern</.link>
      <nav aria-label="Site">
        <.link href="/components">Components</.link>
        <.link href="/docs/getting-started/installation">Install</.link>
      </nav>
      <.button class="site-search" phx-click={LanternUI.open_dialog("search")}>
        <.icon name="magnifying-glass" /> Search
      </.button>
      <nav aria-label="Project">
        <.link href={"#{@github}/blob/main/CHANGELOG.md"}>v{@version}</.link>
        <.link href={@github}>GitHub</.link>
        <.link href="https://hex.pm/packages/lantern_ui">Hex</.link>
      </nav>
      <.button variant="ghost" data-theme-toggle>
        Theme<span class="lui-sr-only on-light">: light</span><span class="lui-sr-only on-dark">: dark</span>
      </.button>
      <button class="menu-button" aria-label="Menu" popovertarget="site-nav"><.icon name="bars-3" /></button>
    </header>
    <div class={["site-body", @nav && "with-nav"]}>
      <div id="site-nav" class="site-nav" popover>
        <.navlist aria-label="Components" heading="Components">
          <.navlink :for={c <- Catalog.all()} {link_to(c.path)} active={c.path == @current}>{c.name}</.navlink>
        </.navlist>
        <.navlist :for={{group, pages} <- Catalog.groups()} aria-label={group} heading={group}>
          <.navlink :for={p <- pages} {link_to(p.path)} active={p.path == @current}>{p.name}</.navlink>
        </.navlist>
        <.navlist aria-label="Project links" heading={"Lantern #{@version}"} class="narrow">
          <.navlink href={@github}>GitHub</.navlink>
          <.navlink href="https://hex.pm/packages/lantern_ui">Hex</.navlink>
        </.navlist>
      </div>
      <main id="main" tabindex="-1">{render_slot(@inner_block)}</main>
    </div>
    <.live_component module={Search} id="site-search" />
    """
  end

  @doc "New pages share one live session. Everything else is a normal page load."
  def link_to("/components" <> _ = path), do: %{navigate: path}
  def link_to(path), do: %{href: path}

  # A light as nautical charts print it: a position dot and a magenta flare.
  defp mark(assigns) do
    ~H"""
    <svg viewBox="0 0 24 24" width="22" height="22" aria-hidden="true">
      <circle cx="6" cy="18" r="3.25" fill="currentColor" />
      <path d="M8.6 15.4C8.8 9.500 13 4 21.5 2.5 20 11 14.5 15.2 8.6 15.4z" fill="var(--lantern-accent)" />
    </svg>
    """
  end
end
