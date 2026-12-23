import { Socket } from "phoenix"
import { LiveSocket } from "phoenix_live_view"
import LanternUIHooks from "lantern_ui/priv/static/lantern_ui_hooks.js"
import LanternUIAgentHooks from "lantern_ui/priv/static/lantern_ui_agent.js"

export function connect({ hooks = {}, uploaders = {} } = {}) {
  const csrf = document.querySelector("meta[name='csrf-token']").content
  const liveSocket = new LiveSocket("/live", Socket, {
    hooks: { ...LanternUIHooks, ...LanternUIAgentHooks, ...hooks },
    uploaders,
    params: () => ({ _csrf_token: csrf, nav: document.cookie.match(/(?:^|; )nav=([^;]*)/)?.[1] }),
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

// A preview in a frame follows the theme of the page around it.
window.addEventListener("storage", ({ key, newValue }) => {
  if (key !== "theme") return
  document.documentElement.classList.toggle("dark", newValue === "dark")
  document.documentElement.classList.toggle("light", newValue !== "dark")
})

// Remember which sidebar groups are open. The shell keeps its own collapsed state.
document.addEventListener(
  "click",
  ({ target }) => {
    if (!target.closest('[data-part="nav-disclosure"]')) return
    setTimeout(() => {
      const open = document.querySelectorAll('[data-part="nav-disclosure"][data-expanded]')
      const names = Array.from(open, (group) => group.title.replace(/\W+/g, "-")).join(".")
      document.cookie = `nav=${names}; path=/; max-age=31536000; samesite=lax`
    })
  },
  true // The shell stops this click when the sidebar is collapsed.
)
