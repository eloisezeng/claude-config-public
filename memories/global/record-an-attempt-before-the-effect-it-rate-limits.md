---
name: record-an-attempt-before-the-effect-it-rate-limits
description: Where a stored mark is what stops an effect repeating, write the mark BEFORE the effect so it records the attempt — writing it after leaves the rate unbounded for as long as the effect keeps failing
metadata:
  type: feedback
scope: global
---

Where a persisted mark is the only thing stopping an effect from repeating — a refresh
window, a once-only offer, a reminder, a retry ceiling, an alert cooldown — the mark and the
effect are ONE function, and the ORDER of the two is load-bearing in a way that reads as a
detail.

Write the MARK FIRST, so it records the ATTEMPT rather than the success. The two failure
modes are not symmetric:

- Mark AFTER the effect: every attempt that fails before the mark lands finds no mark and
  tries again, so the effect's rate is UNBOUNDED for exactly as long as it keeps failing.
  That is usually the state the requirement forbids by name, and it is worst when the
  dependency is down, which is when nobody is reading logs.
- Mark BEFORE the effect: a crash between the two costs ONE lost attempt. That is almost
  always a cost the design already states it accepts, and no requirement mentions it.

Name the mark for what it records (`lastCalledOutAt`, `offeredAt`), not for what it permits,
and put it where the effect's own lifetime cannot reach: a browser service worker, a job
runner and a serverless handler are all restarted as a matter of course, so a gap held in a
module variable is reset many times an hour while every line of the rule reads correct.

Pin it with a test that asks ONE instance twice with the dependency THROWING, asserting the
second ask is refused and the attempt count is still 1 — a per-fixture test that hands over
"already done" by hand supplies the very answer the mark exists to keep, and cannot see this
class at all. Measured 2026-11-29: two independent requirements in one arc (a 24-hour catalogue
refresh ceiling, a once-per-Template share offer) both reduced to this one shape —
