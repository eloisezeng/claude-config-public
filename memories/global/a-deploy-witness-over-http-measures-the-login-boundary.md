---
name: a-deploy-witness-over-http-measures-the-login-boundary
description: a done-check that proves a deploy by fetching the app's own URL is usually unsatisfiable for reasons unrelated to the deploy — an auth redirect, or no HTTP client in the container — so read the deployed ARTIFACT (image tag plus a content grep carrying a positive control) instead
metadata:
  type: feedback
scope: global
---

"Confirm the deployed artifact carries the change" invites a probe that fetches the running app and
greps the response for the new copy. That probe tends to be **unsatisfiable for reasons that have
nothing to do with the deploy**, and it fails in the direction that looks like a deploy failure.

Two causes, both measured on one box in one session, 2026-11-12:

- **No HTTP client in the container.** `curl` was absent (`command -v curl` → `RC=127`), so every
  invocation errored out and the check reported the box unreachable. The runtime that *is* present is
  the app's own — `node -e` with global `fetch`, delivered base64 through `fly ssh console -C` so the
  argument survives quoting.
- **An auth boundary on reads.** Every GET to the dashboard answered `302 → /login?next=…`, so an
  unauthenticated probe can never see the page under test. Following redirects makes this worse, not
  better: it returns a healthy 2,554-byte **login page**, and a naive length-or-status check passes.

**Read the artifact, not the surface.** Two independent reads, neither needing a credential:

1. **The image tag**, which carries the deployed commit (`registry.fly.io/<app>:gh-<40-hex>`), with an
   ancestor test that it CONTAINS the work. That is the merge-SHA pin — a green deploy run beside a
   different image is not your change deployed.
2. **The built bundle's content** (`grep -rl '<new copy>' /app/.next/server`), because an image tag is
   an identity and not evidence of content.

**The content read needs a POSITIVE CONTROL or it fails open.** Grep for a string the CURRENT page
already renders and require it to be found. Without it, "the new string is absent" and "this grep can
see nothing at all" are the same reading, and the check silently stops working the day the bundle
layout moves — while still printing a confident deploy verdict. Report a missing control as the
INSTRUMENT being blind, never as a deploy failure.

**Why:** a done-check written the obvious way shelled out to `curl` and required the tab in the body.
It could never have passed. Rewritten against the artifact and verified in both directions on the
live box: control found, deployed SHA read as `8166b49f` and correctly reported as not containing the
lane's work, both content checks correctly absent.

A probe you cannot pass gets widened by hand to go green, and then hides the thing it existed to
catch — so prove a deploy witness can pass, not only that it can fail.

Related: [[a-gated-deploy-step-makes-the-image-check-unsatisfiable]] is the other reason this check
can be unsatisfiable, and it is a different mechanism — there the pipeline really did ship nothing
and the tell is elapsed time. [[a-guard-must-be-satisfiable-not-just-failable]] ·
[[absence-needs-a-probe-that-could-see-presence]] · [[watch-the-run-you-triggered]]
