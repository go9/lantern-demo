import { Socket } from "phoenix"
import { LiveSocket } from "phoenix_live_view"
import LanternUIHooks from "lantern_ui/priv/static/lantern_ui_hooks.js"

export function connect({ hooks = {}, uploaders = {} } = {}) {
  const csrf = document.querySelector("meta[name='csrf-token']").content
  const liveSocket = new LiveSocket("/live", Socket, {
    hooks: { ...LanternUIHooks, ...hooks },
    uploaders,
    params: { _csrf_token: csrf },
  })
  liveSocket.connect()
  window.liveSocket = liveSocket
}

// localStorage throws when the browser blocks it.
const store = (area, key, value) => {
  try {
    return value === undefined ? window[area].getItem(key) : window[area].setItem(key, value)
  } catch (_) {}
}

document.addEventListener("click", async ({ target }) => {
  const copy = target.closest("[data-copy]")
  if (copy) {
    await navigator.clipboard.writeText(document.getElementById(copy.dataset.copy).textContent)
    const label = copy.textContent
    if (label === "Copied") return
    copy.textContent = "Copied"
    setTimeout(() => (copy.textContent = label), 1500)
  } else if (target.closest("[data-theme-toggle]")) {
    const root = document.documentElement
    const dark = root.classList.toggle("dark")
    root.classList.toggle("light", !dark)
    store("localStorage", "theme", dark ? "dark" : "light")
  }
})

// The list of components keeps its place from page to page.
const nav = () => document.getElementById("site-nav")
const keep = () => nav() && store("sessionStorage", "nav", nav().scrollTop)
const restore = () => nav() && (nav().scrollTop = store("sessionStorage", "nav") || 0)
addEventListener("pagehide", keep)
addEventListener("phx:page-loading-start", keep)
addEventListener("phx:page-loading-stop", restore)
restore()
