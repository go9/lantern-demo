defmodule LanternDemoWeb.Router do
  use Phoenix.Router

  import Phoenix.Controller
  import Phoenix.LiveView.Router

  pipeline :browser do
    plug(:accepts, ["html"])
    plug(:fetch_session)
    plug(:fetch_live_flash)
    plug(:put_root_layout, html: {LanternDemoWeb.Layouts, :root})
    plug(:protect_from_forgery)
    plug(:put_secure_browser_headers)
  end

  pipeline(:site, do: plug(:assign, frame: :site))
  pipeline(:tools, do: plug(:assign, frame: :tools))
  pipeline(:frame, do: plug(:put_look))

  # The whole page in the look its address asks for.
  def put_look(conn, _opts),
    do: assign(conn, :look, if(conn.params["look"] == "beautiful", do: "beautiful"))

  # The /app demo keeps per-visitor state keyed by a random id in the session cookie.
  def ensure_app_sid(conn, _opts) do
    case Plug.Conn.get_session(conn, "app_sid") do
      nil ->
        sid = Base.url_encode64(:crypto.strong_rand_bytes(12), padding: false)
        Plug.Conn.put_session(conn, "app_sid", sid)

      _ ->
        conn
    end
  end

  pipeline :app_session do
    plug(:assign, frame: :app)
    plug(:ensure_app_sid)
  end

  scope "/app", LanternDemoWeb do
    pipe_through(:browser)
    pipe_through(:app_session)

    live("/", AppLive, :index)
    live("/*path", AppLive, :page)
  end

  scope "/", LanternDemoWeb do
    pipe_through([:browser, :site])

    live_session :site do
      live("/", HomeLive)
      live("/components", ComponentsLive, :index)
      live("/components/:slug", ComponentsLive, :show)
      live("/agent", AgentLive)
      live("/docs/:section/:page", GuidesLive)
      live("/blocks/:name", BlocksLive)
      live("/looks/:page", LooksLive)
      live("/preview/:slug/:example", FrameLive)
    end
  end

  scope "/", LanternDemoWeb do
    pipe_through([:browser, :site, :frame])
    live("/agent/chat", ChatLive)
  end

  # The tools bring their own styles and scripts.
  scope "/", LanternDemoWeb do
    pipe_through([:browser, :tools])

    live_session :tools do
      live("/db", DemoLive)
      live("/storage", S3DemoLive)
      live("/livecode", LiveCodeDemoLive)
    end
  end
end
