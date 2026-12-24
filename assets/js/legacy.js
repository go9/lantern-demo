// Everything the pages that have not moved yet still need.
import { LanternGrid } from "lantern/priv/static/lantern/hooks.js"
import { LanternS3Download, S3 } from "lantern_s3/priv/static/lantern_s3_uploader.js"
import { LiveCode } from "livecode/priv/static/livecode/livecode.js"
import { connect } from "./socket.js"

// Loaded only on the two pages that ask for a check before they create a sandbox.
const TurnstileWidget = {
  mounted() {
    const render = () =>
      window.turnstile.render(this.el, {
        sitekey: this.el.dataset.sitekey,
        callback: (token) => this.pushEvent("sandbox_token", { token }),
      })
    if (window.turnstile) return render()
    const script = document.createElement("script")
    script.src = "https://challenges.cloudflare.com/turnstile/v0/api.js?render=explicit"
    script.onload = render
    document.head.append(script)
  },
}

const DocsExample = {
  mounted() {
    this.active = "preview"
    this.el.addEventListener("click", (e) => {
      const tab = e.target.closest("[data-tab]")
      if (!tab) return
      this.active = tab.dataset.tab
      this.apply()
    })
    this.apply()
  },
  apply() {
    this.el.querySelectorAll("[data-tab]").forEach((t) =>
      t.setAttribute("aria-selected", String(t.dataset.tab === this.active))
    )
    this.el.querySelectorAll("[data-panel]").forEach((p) => {
      p.hidden = p.dataset.panel !== this.active
    })
  },
  updated() {
    this.apply()
  },
}

connect({
  hooks: { DocsExample, LanternGrid, LanternS3Download, LiveCode, TurnstileWidget },
  uploaders: { S3 },
})
