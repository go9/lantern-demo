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

  def init(opts), do: opts

  def call(conn, _opts) do
    case target(conn.path_info) do
      nil -> conn
      to -> conn |> put_resp_header("location", to) |> send_resp(301, "") |> halt()
    end
  end

  defp target(["components", "theming"]), do: "/docs/foundations/colors"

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
