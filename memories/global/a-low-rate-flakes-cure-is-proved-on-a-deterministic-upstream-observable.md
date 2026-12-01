---
name: a-low-rate-flakes-cure-is-proved-on-a-deterministic-upstream-observable
description: A rate answers which side OWNS an intermittent failure and can never show one cured; find the deterministic observable upstream of the failure, which in a dev-server e2e harness is the request log's first-hit cost naming which phase pays each module's compile
metadata:
  type: feedback
  scope: global
---

A measured rate and a measured cure are two different experiments, and only the first is a rate.

**The rate answers ATTRIBUTION.** Run the same instrument on both sides — the branch and the
baseline, alternating so ambient drift loads both equally — and the comparison says who owns the
defect. That is all it can say. Measured 2026-11-20 on `your-project`: `todo25-lanes-sync.spec.ts:44`
failed **1 of 6** cold full suites on the branch and **1 of 6** at `main`, the same line and the same
33 s on both sides, which retired "this branch is a regression" in twelve runs and about fifty
minutes. See `[[an-intermittent-failure-is-a-rate-not-an-environment]]` for how to sample one.

**A rate cannot show a cure, at any price you will pay.** At 17% per run, "it did not red in N runs
after the fix" is nearly as likely under no fix at all, so the honest after-measurement is not more
runs. Find the DETERMINISTIC observable one step UPSTREAM of the failure — the mechanism's own
footprint, present on every run including the green ones — and show that it is gone. One run then
settles it, and the claim is about the mechanism rather than about luck.

**In a `next dev` e2e harness that observable is already being printed.** `DEBUG=pw:webserver`
surfaces the dev server's request log through Playwright; Next reports each request's server time;
and a route module's FIRST hit is the one that pays its compile. One cold GREEN run therefore says
which modules were still cold at each phase of a spec, and so which compile events can land inside a
timed window. A compile is not merely slow: the dev server broadcasts the resulting Fast Refresh
update to every page open on it, and an update the client cannot apply locally REMOUNTS the
component tree, discarding whatever state the test had armed.

Measured, same arc: `PUT /api/sync/takes` at 73 ms and `GET /api/gallery/publish` at 84 ms paid
their first compile inside the recording window of a spec whose assertion then read
`data-recorder-live="false"`. The fix compiled those modules in the spec's warm-up instead, with one
awaited authenticated GET each — a route module is one file for every method, so a GET compiles the
PUT the product will use. Requests inside the timed window costing over 50 ms went **2 before, 0
after**, with nothing above 22 ms, and the spec's own duration moved 17.0 s to 17.1 s because the
warm-up pays what the timed phase used to.

**An aborted request's side effect is unlogged and happens anyway.** The same warm-up's own page
request was still in flight when its context closed, so it appeared in no log — while the server
compiled that route regardless and broadcast the update. Allowed to finish it cost 279 ms. So a
request log is evidence about what the server was ASKED, never a complete account of what it DID,
and a phase that closes early hides its own heaviest event. Awaiting two cheap requests is what let
that one land where it belonged.

Two guards on this method. A single-subject instrument cannot see a cross-subject cause: three cold
parallel copies of the one failing spec passed 3 of 3 attempts on each side, because all three
compile the same routes, and only the full suite — where another worker's compile hits your page —
reproduces it. And a fix of this shape removes the events measured on THIS machine in THIS window;
say so in the code, because the class stays open for whatever compiles late elsewhere
(`[[a-load-flake-names-the-regime-it-was-measured-in]]`).
