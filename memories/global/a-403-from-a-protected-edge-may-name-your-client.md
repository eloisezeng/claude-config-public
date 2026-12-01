---
name: a-403-from-a-protected-edge-may-name-your-client
description: A 403 on a live verification probe can be the edge refusing your HTTP client's user agent rather than the origin refusing the request — control it with a second client before reading it as a regression
metadata:
  type: feedback
scope: global
---

A `403 Forbidden` from a protected edge (Cloudflare and friends) is a fact about what did not answer **your client**, and never a verdict about the origin.
The costly shape is a post-deploy verification probe: it reads 403, reports the deployed artifact as missing the change, and accuses the merge you just made — the one party that did nothing wrong.

**Control it with a SECOND client before believing it.**
Measured 2026-11-28: a `urllib.request` poller read 403 on all 45 attempts, including the first, and printed `DEADLINE REACHED WITHOUT THE account MEMBER`; the same URL fetched from a sandbox answered `200` with exactly the expected body, and that same `fetch` carrying `user-agent: Python-urllib/3.13` answered 403 with a Cloudflare challenge page.
The user agent was the whole difference.

Two consequences:

- **Every attempt failing, including the FIRST, is the tell.** A deploy that has not landed yet answers the OLD body, not a refusal, so a uniform refusal from the first second is about the request rather than about timing. Read the first attempt before reading the deadline line.
- **Send a browser-like user agent from any live probe**, and when a 403 appears anyway, re-fetch once with a different client and compare — exactly what `[[absence-needs-a-probe-that-could-see-presence]]` demands of any check that reduces to a boolean, trusting least the probe you wrote yourself to confirm what you expected.

This is the same class as `[[an-event-loop-bound-timeout-accuses-the-network]]`: the error names the party that stayed silent, and the party that stayed silent is usually the instrument.
