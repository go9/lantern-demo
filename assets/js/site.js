import "phoenix_html"
import { connect } from "./socket.js"

// For the file upload page: counts to 100 and sends nothing. With `fail`, the first try stops halfway.
const tried = new Set()
function Demo(entries) {
  for (const entry of entries) {
    const { name } = entry.file
    const fails = entry.meta.fail && !tried.has(name)
    tried.add(name)
    let progress = 0
    const timer = setInterval(() => {
      progress += 10
      if (!fails || progress < 60) return progress <= 100 && entry.progress(progress)
      clearInterval(timer)
      entry.error()
    }, 200)
    entry.onCancel(() => clearInterval(timer))
    entry.onDone(() => clearInterval(timer))
  }
}

connect({ uploaders: { Demo } })
