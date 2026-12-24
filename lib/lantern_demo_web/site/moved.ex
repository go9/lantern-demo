defmodule LanternDemoWeb.Site.Moved do
  @moduledoc "Sends old addresses to where the page lives now."
  import Plug.Conn

  alias LanternDemoWeb.Site.Catalog
  alias LanternDemoWeb.Site.Readme

  @moved %{
    ["docs"] => "/components",
    ["whats-new"] => Readme.source_url("CHANGELOG.md"),
    ["docs", "getting-started"] => "/docs/getting-started/installation",
    ["docs", "getting-started", "theming"] => "/docs/foundations/colors",
    ["docs", "blocks"] => "/blocks/dashboard",
    ["docs", "tools"] => "/db",
    ["preview", "app-shell"] => "/components/app-shell"
  }

  # The old docs had one page for several components. This is the first one of each.
  @docs %{
    "icons" => "icon",
    "status" => "status-glyph",
    "app-shell" => "app-shell",
    "panels" => "sheet",
    "dividers" => "separator",
    "buttons" => "button",
    "text-inputs" => "input",
    "choice" => "checkbox",
    "select" => "select",
    "slider" => "slider",
    "date-time" => "date-picker",
    "tables-lists" => "table",
    "data-table" => "data-table",
    "stat-cards" => "stat",
    "charts" => "charts",
    "accordion-timeline" => "accordion",
    "alerts" => "alert",
    "toasts" => "toast",
    "loading" => "loading",
    "empty-states" => "empty-state",
    "dialogs" => "modal",
    "sheet" => "sheet",
    "popover-tooltip" => "popover",
    "menus" => "dropdown",
    "command" => "command",
    "tabs" => "tabs",
    "breadcrumb-pagination" => "breadcrumb",
    "nav-list" => "navlist",
    "chat-kit" => "message"
  }

  # Components that are part of another one now, or gone.
  @replaced %{
    "menu" => "dropdown",
    "date-range-popover" => "date-picker",
    "resource-list" => "list-row",
    "inspector" => "side-panel",
    "price-grid" => "price-cell",
    "scroll-area" => "card",
    "state-glyph" => "status-glyph",
    "topology-svg" => "flow-canvas",
    "matrix-table" => "table",
    "stage-strip" => "timeline",
    "area-chart" => "charts",
    "bar-chart" => "charts",
    "line-chart" => "charts",
    "sparkline" => "charts",
    "progress-meter" => "progress",
    "chat-kit" => "message"
  }

  def init(opts), do: opts

  def call(conn, _opts) do
    case target(conn.path_info) do
      nil -> conn
      to -> conn |> put_resp_header("location", to) |> send_resp(301, "") |> halt()
    end
  end

  defp target(["components", "theming"]), do: "/docs/foundations/colors"

  defp target(["components", slug]) when is_map_key(@replaced, slug),
    do: "/components/#{@replaced[slug]}"

  defp target(["components", slug]), do: if(!Catalog.get(slug), do: "/components")
  defp target(["docs", section, _]) when section in ["blocks", "tools"], do: "/components"

  defp target(["docs", _section, page]) when is_map_key(@docs, page),
    do: "/components/#{@docs[page]}"

  defp target(["docs", _section] = path), do: @moved[path] || "/components"
  defp target(path), do: @moved[path]
end
