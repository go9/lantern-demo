// A small stand-in for Mermaid on this site, loaded with the first diagram. It draws flow charts
// (`A[Label] --> B`) and sequence charts (`A->>B: text`), and refuses the rest, which then shows
// as text. An app uses Mermaid itself: see the docs of `diagram/1`.

const esc = (text) => String(text).replace(/[&<>"']/g, (c) => `&#${c.charCodeAt(0)};`)
const textWidth = (text) => text.length * 7.6 + 32

export function draw(source, { colors, font }) {
  const [kind, ...lines] = source.split("\n").map((line) => line.trim()).filter((line) => line && !line.startsWith("%%"))
  const shape = /^(?:flowchart|graph) (LR|TD|TB)$/.exec(kind)
  const [width, height, body] = shape ? flow(shape[1] === "LR", lines, colors) : kind === "sequenceDiagram" ? sequence(lines, colors) : []
  if (!body) throw new Error(`Cannot draw ${kind}`)
  return (
    `<svg xmlns="http://www.w3.org/2000/svg" width="100%" style="max-width: ${width}px" viewBox="0 0 ${width} ${height}" ` +
    `font-family="${esc(font)}" font-size="14" text-anchor="middle" dominant-baseline="central">` +
    `<defs><marker id="arrow" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="7" markerHeight="7" orient="auto">` +
    `<path d="M0 0L10 5L0 10z" fill="${colors.fgMuted}"/></marker></defs>${body}</svg>`
  )
}

const box = (x, y, w, h, label, colors) =>
  `<rect x="${x}" y="${y}" width="${w}" height="${h}" rx="6" fill="${colors.accentSoft}" stroke="${colors.accent}"/>` +
  `<text x="${x + w / 2}" y="${y + h / 2}" fill="${colors.fg}">${esc(label)}</text>`

const line = (x1, y1, x2, y2, colors, dashed) =>
  `<line x1="${x1}" y1="${y1}" x2="${x2}" y2="${y2}" stroke="${colors.fgMuted}" stroke-width="1.5" marker-end="url(#arrow)"${dashed ? ' stroke-dasharray="5 4"' : ""}/>`

// Nodes in columns (LR) or rows (TD) by their distance from the start.
function flow(across, lines, colors) {
  const labels = new Map()
  const edges = []
  const node = (part) => {
    const [, id, label] = /^([\w-]+)(?:\[\s*"?(.*?)"?\s*\])?$/.exec(part.trim()) || []
    if (!id) throw new Error(`Cannot read ${part}`)
    if (label || !labels.has(id)) labels.set(id, label || labels.get(id) || id)
    return id
  }
  for (const text of lines) {
    if (/^(click|style|classDef|class)\s/.test(text)) continue
    const ids = text.split(/\s*-->\s*/).map(node)
    for (let i = 1; i < ids.length; i++) edges.push([ids[i - 1], ids[i]])
  }
  if (!labels.size) return []

  const rank = new Map([...labels.keys()].map((id) => [id, 0]))
  for (let pass = 0; pass < labels.size; pass++) for (const [a, b] of edges) rank.set(b, Math.max(rank.get(b), rank.get(a) + 1))
  const ranks = []
  for (const [id, r] of rank) (ranks[r] ||= []).push(id)

  const H = 40, GAP = across ? 56 : 40, PAD = 8
  const w = new Map([...labels].map(([id, label]) => [id, textWidth(label)]))
  const at = new Map()
  let offset = PAD, size = 0
  for (const ids of ranks) {
    const widest = Math.max(...ids.map((id) => w.get(id)))
    ids.forEach((id, i) => {
      const cross = PAD + i * (across ? H + 24 : widest + 24)
      at.set(id, across ? { x: offset + (widest - w.get(id)) / 2, y: cross } : { x: cross, y: offset })
    })
    offset += (across ? widest : H) + GAP
    size = Math.max(size, ids.length * (across ? H + 24 : widest + 24))
  }
  const [width, height] = across ? [offset - GAP + PAD, size - 24 + 2 * PAD] : [size - 24 + 2 * PAD, offset - GAP + PAD]

  const arrows = edges.map(([a, b]) => {
    const p = at.get(a), q = at.get(b)
    return across
      ? line(p.x + w.get(a), p.y + H / 2, q.x, q.y + H / 2, colors)
      : line(p.x + w.get(a) / 2, p.y + H, q.x + w.get(b) / 2, q.y, colors)
  })
  const boxes = [...at].map(([id, { x, y }]) => box(x, y, w.get(id), H, labels.get(id), colors))
  return [width, height, arrows.join("") + boxes.join("")]
}

// Participants in columns, one message a row.
function sequence(lines, colors) {
  const people = []
  const messages = []
  for (const text of lines) {
    const [, from, dashed, to, label] = /^(\w+)\s*(--?)>>\s*(\w+)\s*:\s*(.*)$/.exec(text) || []
    if (!from) continue
    for (const id of [from, to]) if (!people.includes(id)) people.push(id)
    messages.push({ from, to, label, dashed: dashed === "--" })
  }
  if (!messages.length) return []

  const COL = Math.max(140, ...messages.map((m) => textWidth(m.label)), ...people.map(textWidth))
  const H = 36, ROW = 44, PAD = 8
  const x = (id) => PAD + COL / 2 + people.indexOf(id) * COL
  const height = PAD + H + messages.length * ROW + 24 + PAD
  const lifelines = people.map(
    (id) =>
      `<line x1="${x(id)}" y1="${PAD + H}" x2="${x(id)}" y2="${height - PAD}" stroke="${colors.border}"/>` +
      box(x(id) - (COL - 24) / 2, PAD, COL - 24, H, id, colors)
  )
  const rows = messages.map(({ from, to, label, dashed }, i) => {
    const y = PAD + H + (i + 1) * ROW
    const dir = x(to) > x(from) ? 1 : -1
    return (
      `<text x="${(x(from) + x(to)) / 2}" y="${y - 12}" fill="${colors.fg}">${esc(label)}</text>` +
      line(x(from), y, x(to) - dir * 2, y, colors, dashed)
    )
  })
  return [2 * PAD + people.length * COL, height, lifelines.join("") + rows.join("")]
}
