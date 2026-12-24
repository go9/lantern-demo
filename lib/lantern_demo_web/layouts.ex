defmodule LanternDemoWeb.Layouts do
  use Phoenix.Component

  import Phoenix.Controller, only: [get_csrf_token: 0]

  alias LanternDemoWeb.Endpoint

  @doc "`@frame` says which pipeline the page came through: `:site`, `:tools` or `:app`."
  def root(assigns) do
    ~H"""
    <!DOCTYPE html>
    <html lang="en" data-lantern-theme={assigns[:look]}>
      <head>
        <meta charset="utf-8" />
        <meta name="viewport" content="width=device-width, initial-scale=1" />
        <meta name="csrf-token" content={get_csrf_token()} />
        <.live_title default="Lantern: Phoenix LiveView components">{assigns[:page_title]}</.live_title>
        <meta
          name="description"
          content="Open-source Phoenix LiveView components: tables, forms, overlays and charts, each shown running with its code."
        />
        <link rel="icon" href={Endpoint.static_path("/favicon.svg")} type="image/svg+xml" />
        <script :if={@frame != :app}>
          (() => {
            let theme
            try { theme = localStorage.getItem("theme") } catch (_) {}
            const dark = theme ? theme === "dark" : matchMedia("(prefers-color-scheme: dark)").matches
            document.documentElement.classList.add(dark ? "dark" : "light")
          })()
        </script>
        <link rel="stylesheet" href={Endpoint.static_path("/assets/css/site.css")} />
        <link :if={@frame != :site} rel="stylesheet" href={Endpoint.static_path("/assets/css/legacy.css")} />
        <script type="module" src={Endpoint.static_path("/assets/js/#{if @frame == :site, do: "site", else: "legacy"}.js")}>
        </script>
        <script
          :if={LanternDemoWeb.PublicAnalytics.key(assigns[:conn])}
          type="module"
          src="/posthog_page_views.js"
        >
        </script>
      </head>
      <body
        data-posthog-key={LanternDemoWeb.PublicAnalytics.key(assigns[:conn])}
        data-posthog-host={LanternDemoWeb.PublicAnalytics.host(assigns[:conn])}
      >
        {@inner_content}
      </body>
    </html>
    """
  end
end
