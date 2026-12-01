---
name: a-test-that-performs-a-step-by-hand-hides-its-missing-writer
description: An end-to-end test that performs one production step itself proves everything downstream of it and nothing upstream, and its own comment makes the substitution read as deliberate
metadata:
  type: feedback
scope: global
---

An end-to-end test that performs a production step BY HAND — injecting the script, sending the
message, seeding the row, calling the handler — proves every stage downstream of that step and
says NOTHING about whether any production code performs it. The substitution is usually written
down in the test's own comment with a good reason beside it (the fixture host has no site key, the
real trigger needs a credential, the native prompt cannot be answered unattended), which is what
makes it dangerous: the next reader sees a deliberate, explained choice rather than a gap, and the
test is green, so nothing anywhere names the absence.

**Why:** the costly shape is a whole feature whose first link is missing while every test of its
later links passes. Measured 2026-11-28 in your-extension-project's Chrome extension: `journey.spec.ts` executed
`content.js` and then sent the `page.loaded` row itself, so it proved that the orchestrator
re-applies a saved change on the next visit — while a census of `extension/src/` found no
`chrome.tabs.onUpdated`, no `chrome.webNavigation` and exactly one caller of `inject`, so in
production no content script ever reached a newly visited page and the row the journey sent by hand
was sent by nothing. A sibling finding in the same census: `chrome.permissions.request` appeared
nowhere at all, while a test asserted the permission "is requested on the Install press".

THE SHARPEST SHAPE of this is a test that calls the handler with the EVENT'S OWN CONSTANT as the
argument, because then the row's title, the requirement id and the constant all agree and the row
reads as covering the event. What is missing is the LISTENER that translates the real event into
that call, and nothing in the test's text looks wrong. Measured 2026-11-30 in your-extension-project: one row called
the harness's `__extEndPreview(RESTART_ENDING)`, which names the restart and disconnects no port,
so deleting the whole `lease.onDisconnect.addListener(...)` block from the artefact the browser
loads left the suite at 234 passed over a page keeping its preview bar, its offer and its artefact
after a real service-worker restart. Prove the gap that way — delete the listener and read the
COUNT — before writing the case, so the gap is measured rather than inherited, and write the case
so it drives the real producer (stop the worker, disconnect the port, kill the process) rather than
the handler.

**How to apply:** for every step an e2e test performs itself, name the production WRITER that
would perform it and grep for it — the census is the test, not the colour. Count the registrations
(`addListener`, the cron entry, the route) and the CALLERS of the function the test calls directly;
one caller that is only reachable from a path already underway means nothing starts it. Where the
environment genuinely cannot reach the real trigger, say so in one named substitution and assert
the half that IS reachable, rather than letting the by-hand step stand in for the whole chain —
and prefer a second extension/app built in a temporary directory with the one permission
pre-declared over abandoning the end-to-end claim. Related: [[absence-needs-a-probe-that-could-see-presence]],
[[measure-a-lanes-inlet-not-its-enable-flag]], [[a-mention-is-not-a-property]].
