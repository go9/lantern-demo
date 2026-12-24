defmodule LanternDemoWeb.PublicAnalytics do
  @moduledoc """
  Whether a page may count a visit with PostHog (cookieless page views). Default off:
  only the paths below, only in production (the config is set only there), only on the
  canonical host, only with a key.
  """

  # The interactive sandboxes (/db, /storage), /app and /preview are deliberately absent.
  @paths ~w(/ /components /agent /livecode)
  @prefixes ~w(/components/ /docs/ /blocks/ /looks/)

  @doc "The PostHog project key for this request, or nil."
  def key(%Plug.Conn{} = conn) do
    config = Application.get_env(:lantern_demo, :posthog_page_views, [])
    key = config[:api_key]

    if is_binary(key) and key != "" and public?(conn.request_path) and
         conn.host == LanternDemoWeb.Endpoint.config(:url)[:host],
       do: key
  end

  def key(_), do: nil

  @doc "The PostHog API host (origin) when `key/1` is set, or nil."
  def host(conn) do
    if key(conn), do: Application.get_env(:lantern_demo, :posthog_page_views)[:host]
  end

  defp public?(path), do: path in @paths or String.starts_with?(path, @prefixes)
end
