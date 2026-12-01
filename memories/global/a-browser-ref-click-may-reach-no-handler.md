---
name: a-browser-ref-click-may-reach-no-handler
description: A browser-extension click on an element ref can produce ZERO network traffic and no state change while the page's own element.click() fires the handler, so prove a click landed by its EFFECT and never by the tool reporting "Clicked"
scope: global
metadata:
  type: feedback
---

A click driven through a browser-automation tool — by coordinate or by element ref — may never reach
the page's handler. The tool answers `Clicked on element ref_675` either way, so that answer is not
evidence. Measured 2026-11-03 on the Cloudflare dashboard's "Retry build" button: two coordinate
clicks and one ref click produced no new build and, with network tracking armed, **zero network
requests of any kind**, while `[...document.querySelectorAll("button")].find(b => /Retry build/i
.test(b.textContent)).click()` fired the handler immediately and navigated to the new build. The
button was not disabled (`disabled:false`, no `aria-disabled`), which rules out the obvious reading.

The rule: after any automated click that is supposed to CAUSE something, verify the effect in an
artifact the page does not author for you — a new row in a list, a network request, a changed URL, a
server-side record. Where no effect appears, escalate to an in-page `element.click()` before
concluding the action is unavailable or that permission is missing. Arming the network reader FIRST
is what converts "nothing happened" from a guess into a measurement, because that tool only records
traffic from the moment of its first call, so a click made before it is armed is unobservable.

Related: [[verify-claims-against-artifacts]] · [[absence-needs-a-probe-that-could-see-presence]].
