---
name: a-controlled-input-loses-what-is-typed-before-hydration
description: A controlled React input rendered into server HTML keeps pre-hydration typing in the DOM and never in state, so the form submits empty while the correct value is visibly on screen
metadata:
  type: reference
  scope: global
---

A controlled input (`value={state}` + `onChange`) that is present in a page's SERVER-RENDERED HTML
can be typed into before React attaches its listeners. The browser keeps the text in the DOM; the
`onChange` never runs, so component state stays empty; and the submit handler sends STATE. The
person sees a valid value in the box and is told it is invalid, with nothing stored and nothing on
screen to explain it. A cold build cache, a slow network or a loaded machine widen the window from
milliseconds to seconds.

Fix it in the SHAPE, not with a longer wait: disable every control until the component can record a
change, which makes the window unreachable rather than merely visible. Read "has React attached?"
with `useSyncExternalStore(stableNoop, () => true, () => false)` — it renders the server snapshot
through hydration and the browser one only afterwards — rather than a `setState` in a mount effect,
which answers the same question and adds a cascading-renders lint warning.

That one change also hands an end-to-end suite the product's OWN readiness signal, because
Playwright's `fill` waits for an input to be editable: every spec that drives the form is fixed
without editing one of them.

Pin it by holding the client bundle back (`page.route("**/_next/static/**/*.js", …)`, navigate with
`waitUntil: "commit"` — holding ALL of `_next/static` keeps the stylesheets pending and the page
never reaches `domcontentloaded`) and assert the REQUEST BODY, never the screen: in the broken case
the screen shows the right value and only the body is empty.

Only inputs that reach FIRST PAINT are exposed; one that appears after a click is necessarily
post-hydration. Measured 2026-11-16 on `your-project`: field read `ctl_mwix1kpe`, request body carried
`"handle":""`, server answered `400 invalid handle`. Sibling of
[[a-dual-rendered-component-may-not-read-its-own-clock]] and
[[strictmode-latches-a-dispose-on-cleanup-resource]].
