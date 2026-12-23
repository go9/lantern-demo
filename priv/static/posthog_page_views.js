import posthog from "/posthog.slim.js"

// Cookieless page-view counting for public pages only. The server puts the key on <body>
// for allow-listed pages; no key means nothing here runs.
// PostHog drops a cookieless event without $raw_user_agent and $host: it hashes them into the
// daily anonymous id, then deletes the user agent and IP before storing.
const ALLOWED = new Set([
  "token",
  "distinct_id",
  "$cookieless_mode", "$raw_user_agent",
  "$current_url",
  "$host",
  "$pathname",
  "$title",
  "$lib",
  "$lib_version",
  "$os",
  "$browser",
  "$browser_version",
  "$device_type",
  "$screen_height",
  "$screen_width",
  "$referring_domain",
  "$process_person_profile",
])

// Page views only; no query string or hash; never $set/$set_once.
export function sanitize(event) {
  if (!event || event.event !== "$pageview" || !event.properties) return null
  const properties = Object.fromEntries(Object.entries(event.properties).filter(([k]) => ALLOWED.has(k)))
  try {
    const url = new URL(properties.$current_url)
    properties.$current_url = url.origin + url.pathname
  } catch (_e) {
    return null
  }
  return {...event, $set: undefined, $set_once: undefined, properties}
}

const key = document.body.dataset.posthogKey
if (key) {
  // shortcut: counts the first load only; live navigation between public pages is not
  // counted, which also means nothing is sent once LiveView moves into a non-public page.
  posthog.init(key, {
    api_host: document.body.dataset.posthogHost,
    cookieless_mode: "always",
    persistence: "memory",
    person_profiles: "identified_only",
    capture_pageview: true,
    capture_pageleave: false,
    autocapture: false,
    disable_session_recording: true,
    capture_heatmaps: false,
    capture_dead_clicks: false,
    capture_exceptions: false,
    disable_surveys: true,
    advanced_disable_flags: true,
    disable_external_dependency_loading: true,
    save_referrer: true,
    save_campaign_params: false,
    respect_dnt: true,
    before_send: sanitize,
  })
}
