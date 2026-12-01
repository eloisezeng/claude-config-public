---
name: a-registry-404-right-after-a-push-is-two-facts
description: A container registry's 404 for a tag you just pushed is either read-after-write lag (MANIFEST_UNKNOWN, retry bounded) or a credential it silently refuses (NAME_UNKNOWN, never retry) — read the error code with GET, since HEAD has none
scope: global
metadata:
  type: feedback
---

A registry read issued the moment a push returns can answer 404 for a tag the push just accepted, and a 404 there is TWO different facts that only the error body separates.

- `MANIFEST_UNKNOWN` ("unknown tag=..."): read-after-write lag. Measured on Fly's registry 2026-11-18 over two build-only pushes: 404 for at least 1.5 s / 2.3 s, then 200 at 3.0 s / 3.8 s with exactly the pushed digest. Retry with a bounded deadline (your-web-app chose 30 s, ~8x the measured lag, 250 ms doubling to a 2 s cap) and keep the "tag absent" outcome after it.
- `NAME_UNKNOWN` ("repository not found"): the CREDENTIAL cannot see the repository — Fly answers this, not 401, to a token whose short-lived discharge has expired, while `/v2/` still answers it 200. Waiting cannot fix it; report it as a credential refusal, never as a missing tag.

A HEAD answer has no body, so re-ask a 404 with GET to read the code; treat every code but the transient one (and an unreadable body) as a refusal.

**Why:** a your-web-app deploy asked once, inside the lag window, read its own fresh image as missing and so could not hand live games over; the reader's message ("no image tagged") also hid the credential case behind the same words.

**How to apply:** any read-back of something a push/write just created (registry tag, object store key, CDN path) — measure the lag with a real push before choosing a deadline, and classify the 404 by its code. When reconstructing such an incident from per-invocation CLI logs, remember flyctl names logs by the SECOND and two calls in one second share one file (and it keeps only 10), so a missing log entry is not evidence a call did not happen — measure live instead. Related: [[absence-needs-a-probe-that-could-see-presence]], [[an-event-loop-bound-timeout-accuses-the-network]].
