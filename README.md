# lantern-demo

Live demo and [lantern-ui](https://github.com/go9/lantern-ui) components reference for [lantern](https://github.com/go9/lantern). Public deployment: <https://lantern-demo.flickercloud.com>.

This used to live in `examples/demo` inside `go9/lantern`. It is now its own repo so lantern-ui releases can update the catalog without touching the library.

## Run locally

```bash
docker compose up -d
mix setup
mix phx.server
```

Open <http://localhost:4001>. The components are at <http://localhost:4001/components>; the demo app (a ticket tracker built only from lantern components) is at <http://localhost:4001/app> — sign in with `ada@acme.test` / `lantern`.

## Layout

| Where | What |
|---|---|
| `lib/lantern_demo_web/site/` | The frame: `catalog.ex` (every component with its search words), `shell.ex` (header and navigation), `search.ex`, `code.ex` (examples whose shown code is the code that runs), `moved.ex` (redirects) |
| `lib/lantern_demo_web/examples/` | One module per component page, with one `.html.heex` file per example |
| `lib/lantern_demo_web/live/{home,components}_live.ex` | The home page, the index and the component page |
| `assets/` | `site.css` and `site.js` for the new pages; `legacy.*` for pages that have not moved yet |
| `lib/lantern_demo_web/docs/`, `live/docs_live.ex` | Component pages that have not moved yet, at `/docs/:section/:page` |
| `lib/lantern_demo_web/app/` | The `/app` demo: `app_live.ex` (routing, auth gate, palette, toasts), `shell.ex` (Acme chrome) and `pages/*` |
| `lib/demo_app/store.ex` | In-memory, per-visitor seeded data for `/app` (keyed by a session cookie, pruned after 2 idle hours, capped) |

To move a component to the new page: add `examples/<name>.ex` and its templates, list the module in `@examples` in `catalog.ex`, delete the old page body, and add the old address to `moved.ex`. Until then `/components/:slug` redirects to the old page.

Default database URL:

```text
postgres://postgres:postgres@localhost:5432/lantern_demo
```

Override if needed:

```bash
export LANTERN_DEMO_DATABASE_URL=postgres://postgres:postgres@localhost:5432/lantern_demo
mix lantern_demo.seed
mix phx.server
```

Requires Elixir 1.18.4 / OTP 28 (see `.tool-versions`).

## Deploy

Push to `main`. GitHub Actions compiles, builds `ghcr.io/go9/lantern-demo-app`, and deploys the flicker app `lantern-demo` (project `lantern-demo`).

The repo needs a `FLICKER_TOKEN` GitHub Actions secret (flicker API token). Without it the deploy step fails after the image push.
