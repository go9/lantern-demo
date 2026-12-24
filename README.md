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
| `lib/lantern_demo_web/examples/` | One module per component page. The code a page shows is the code that runs |
| `lib/lantern_demo_web/live/` | Home, the agent overview (`chat_live.ex` is the conversation it shows, `shop_assistant.ex` its script), component pages, guides, blocks, and the tools (`/db`, `/storage`, `/livecode`) |
| `assets/` | `site.css` and `site.js` for the pages; `legacy.*`, `tools.css` for the tools; `acme.css` for `/app` |
| `lib/lantern_demo_web/app/` | The `/app` demo: `app_live.ex` (routing, auth gate, palette, toasts), `shell.ex` (Acme chrome) and `pages/*` |
| `lib/demo_app/store.ex` | In-memory, per-visitor seeded data for `/app` (keyed by a session cookie, pruned after 2 idle hours, capped) |

## Work on a component page

1. Start the site as above. Restart it after a change to Elixir code; run `mix assets.build` after a change in `assets/`. Only `/db` needs the database.
2. The page of a component is `lib/lantern_demo_web/examples/<slug>.ex`. Add an example with `example :name, "Title", "One line that helps to choose it.", ~S""" ... """`.
3. Put its state in `init/1` and its events in `handle_event/3`. An event without a handler answers with a toast.
4. For a new page, add the component to `site/catalog.ex` and a small preview to `examples/previews.ex`.
5. To show a component going through its states, add a `script` with the name of the example. The server plays it and the page gets a Replay button. See `site/example.ex` and `examples/agent/thinking.ex`.
6. Run `mix format` and `mix test`. The tests open every page and check that each code sample is formatted.
7. Take pictures with `bin/shots <slug>` while the site runs. They land in `shots/`: 1440 and 390 px wide, light and dark. The first run may ask for `npx playwright install chromium`.

To try another Lantern version, change the `ref` of `lantern_ui` in `mix.exs` and run `mix deps.get`.
To work on both, replace `deps/lantern_ui` by a link to your copy, put `{:lantern_ui, path: "deps/lantern_ui", override: true}` in `mix.exs`, and do not commit that. Run `mix assets.build` after each `npm run build` there.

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
