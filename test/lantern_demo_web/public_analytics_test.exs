defmodule LanternDemoWeb.PublicAnalyticsTest do
  use ExUnit.Case, async: false

  import Plug.Test

  alias LanternDemoWeb.PublicAnalytics

  @host LanternDemoWeb.Endpoint.config(:url)[:host]

  setup do
    old = Application.get_env(:lantern_demo, :posthog_page_views)
    on_exit(fn -> Application.put_env(:lantern_demo, :posthog_page_views, old) end)

    Application.put_env(:lantern_demo, :posthog_page_views,
      api_key: "phc_fake",
      host: "https://ph.test"
    )
  end

  defp req(path, host \\ @host), do: %{conn(:get, path) | host: host}

  test "public pages count, with the key and host" do
    for path <- ~w(/ /components /components/input /docs/foundations/colors /blocks/x /looks/x /agent /livecode) do
      assert PublicAnalytics.key(req(path)) == "phc_fake", path
    end

    assert PublicAnalytics.host(req("/")) == "https://ph.test"
  end

  test "the per-visitor app and the sandboxes never count" do
    for path <- ~w(/app /app/orders/12 /db /storage /preview/app-shell/x /agent/chat) do
      assert PublicAnalytics.key(req(path)) == nil, path
    end
  end

  test "no key or another host means off" do
    Application.put_env(:lantern_demo, :posthog_page_views, api_key: nil, host: "h")
    assert PublicAnalytics.key(req("/")) == nil
    Application.put_env(:lantern_demo, :posthog_page_views, api_key: "k", host: "h")
    assert PublicAnalytics.key(req("/", "staging.example.org")) == nil
  end
end
