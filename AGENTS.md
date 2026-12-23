# lantern-demo

Live demo and lantern-ui components reference for [lantern](https://github.com/go9/lantern) and [lantern-ui](https://github.com/go9/lantern-ui).

- **Deploy** is a push to `main`. GitHub Actions builds `ghcr.io/go9/lantern-demo-app` and deploys the flicker app `lantern-demo` (project `lantern-demo`).
- **Deps:** `lantern` from GitHub (`go9/lantern`); `lantern_ui` from GitHub at the commit pinned in `mix.exs`.
- **Elixir pin:** 1.18.4 / OTP 28 — see `.tool-versions`.
- **Assets:** `mix assets.build` after changing `assets/`; `mix phx.server` watches them. Built files are not committed.
