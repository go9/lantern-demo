import Config

port = String.to_integer(System.get_env("PORT", "4001"))

config :lantern_demo, LanternDemoWeb.Endpoint,
  url: [host: "localhost"],
  http: [ip: {127, 0, 0, 1}, port: port],
  server: true,
  adapter: Bandit.PhoenixAdapter,
  secret_key_base: String.duplicate("lantern_demo_secret", 4),
  live_view: [signing_salt: "lantern_demo_salt"],
  # LiveView uploads need it.
  pubsub_server: LanternDemo.PubSub,
  render_errors: [formats: [html: LanternDemoWeb.ErrorHTML], layout: false]

# Dev only: lets a tunneled/proxied origin (bb connect, ngrok) open the LiveView
# socket. Production keeps Phoenix's default origin check.
if config_env() == :dev do
  config :lantern_demo, LanternDemoWeb.Endpoint,
    check_origin: false,
    watchers: [esbuild: {Esbuild, :install_and_run, [:site, ~w(--watch)]}]
end

if config_env() == :prod do
  config :lantern_demo, LanternDemoWeb.Endpoint,
    cache_static_manifest: "priv/static/cache_manifest.json"
end

# The keys of the credential_setup page stay out of the log.
config :phoenix, :filter_parameters, ["password", "token", "secret"]

config :esbuild,
  version: "0.25.4",
  site: [
    args:
      ~w(js/site.js js/legacy.js css/site.css css/legacy.css --bundle --splitting --format=esm --target=es2022
         --outdir=../priv/static/assets --external:/fonts/*),
    cd: Path.expand("../assets", __DIR__),
    env: %{"NODE_PATH" => Path.expand("../deps", __DIR__)}
  ]

config :phoenix, :json_library, Jason

# Cloudflare Turnstile — default to always-pass test keys for local dev.
# Override TURNSTILE_SITE_KEY and TURNSTILE_SECRET_KEY in production.
config :lantern_demo,
  turnstile_site_key: System.get_env("TURNSTILE_SITE_KEY", "1x00000000000000000000AA"),
  turnstile_secret_key:
    System.get_env("TURNSTILE_SECRET_KEY", "1x0000000000000000000000000000000AA"),
  # Flicker branch sandbox — omit in local dev to fall back to raw Postgres.
  flicker_api_key: System.get_env("FLICKER_API_KEY"),
  flicker_database_id: System.get_env("FLICKER_DATABASE_ID")

# Both demos share the slot+queue admission engine: 5 concurrent sessions per
# pool with a FIFO wait queue.
config :lantern_demo, LanternDemo.SandboxManager,
  pools: %{
    db: [max: 5, provider: LanternDemo.Sandbox.DbProvider],
    # S3 upload sessions are short so slots recycle fast (upload → browse → done);
    # the DB demo keeps the manager-wide default.
    s3: [max: 5, provider: LanternDemo.S3Sandbox.PrefixProvider, ttl_seconds: 60]
  }

# S3 upload sandbox (optional). Backed by a single flicker-managed bucket reached
# through flicker's S3 gateway (storage.flickercloud.com) with a bucket-scoped
# Flicker BucketCredential — no provider root key in this public app. Sessions
# isolate by prefix. Unset ⇒ the upload demo shows a "coming soon" state; the
# rest of the page is fine.
config :ex_aws, json_codec: Jason

# ExAws' default HTTP client is hackney, which isn't a dep here — use the Req
# adapter shipped in ex_aws (we already depend on :req). Without this, every
# server-side S3 call (Explorer listing, completion head-sweep, reaper
# delete_prefix) crashes with "ExAws.Request.Hackney is not available".
config :ex_aws, http_client: ExAws.Request.Req

config :ex_aws,
  access_key_id: System.get_env("S3_ACCESS_KEY_ID"),
  secret_access_key: System.get_env("S3_SECRET_ACCESS_KEY")

config :ex_aws, :s3,
  scheme: "https://",
  host: System.get_env("S3_ENDPOINT", "storage.flickercloud.com"),
  region: System.get_env("S3_REGION", "auto")

config :lantern_demo, :s3_sandbox_bucket, System.get_env("S3_SANDBOX_BUCKET")
