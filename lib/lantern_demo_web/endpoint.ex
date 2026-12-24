defmodule LanternDemoWeb.Endpoint do
  use Phoenix.Endpoint, otp_app: :lantern_demo

  @session_options [
    store: :cookie,
    key: "_lantern_demo_key",
    signing_salt: "lantern_demo_session",
    same_site: "Lax"
  ]

  socket("/live", Phoenix.LiveView.Socket,
    websocket: [connect_info: [session: @session_options]],
    longpoll: [connect_info: [session: @session_options]]
  )

  plug(Plug.Static,
    at: "/",
    from: :lantern_demo,
    gzip: true,
    only_matching: ~w(assets agent-screen favicon fonts logo pictures posthog sites waves)
  )

  plug(Plug.RequestId)
  plug(Plug.Telemetry, event_prefix: [:phoenix, :endpoint])
  plug(Plug.Parsers, parsers: [:urlencoded, :multipart], pass: ["*/*"])
  plug(Plug.MethodOverride)
  plug(Plug.Head)
  plug(Plug.Session, @session_options)
  plug(LanternDemoWeb.Site.Moved)
  plug(LanternDemoWeb.Router)
end
