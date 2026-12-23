defmodule LanternDemoWeb.Site.Moved do
  @moduledoc "Sends old addresses to where the page lives now."
  import Plug.Conn

  alias LanternDemoWeb.Docs.Nav
  alias LanternDemoWeb.Site.Catalog

  @moved %{
    ["docs"] => "/components",
    ["whats-new"] => "https://github.com/go9/lantern-ui/blob/main/CHANGELOG.md",
    ["docs", "forms", "buttons"] => "/components/button",
    ["docs", "getting-started"] => "/docs/getting-started/installation",
    ["docs", "getting-started", "theming"] => "/docs/foundations/colors",
    ["docs", "blocks"] => "/blocks/dashboard",
    ["docs", "tools"] => "/db"
  }

  # Components that the library folds into another one or removes.
  @replaced %{
    "menu" => "dropdown",
    "action-bar" => "dropdown",
    "date-range-popover" => "date-picker",
    "resource-list" => "list-row",
    "inspector" => "description-list",
    "side-panel" => "sheet",
    "waterfall" => "timeline",
    "meter" => "progress",
    "navlist" => "app-shell",
    "media-tile" => "card",
    "thumbnail" => "card",
    "price-grid" => "table",
    "scroll-area" => "card",
    "state-glyph" => "status-glyph"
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

  # A component without examples here still has its old page.
  defp target(["components", slug]) do
    case Catalog.get(slug) do
      %{path: "/components/" <> _} -> nil
      %{path: path} -> path
      nil -> Nav.legacy_path(slug) || "/components"
    end
  end

  defp target(["docs", _section] = path), do: @moved[path] || "/components"
  defp target(path), do: @moved[path]
end
