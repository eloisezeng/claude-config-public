---
name: a-speculative-probes-expected-404-must-not-share-the-error-channel
description: A watcher that probes a not-yet-existing future resource files its expected 404 as an error, which makes the all-quiet state unreachable and trains the reader to skim real errors
metadata:
  type: feedback
scope: global
---

A monitor that looks ahead — next academic year's page, next quarter's report, a resource that will
exist later — probes a URL that does not exist yet, deliberately, so the new thing is picked up the
day it appears. That expected 404 then gets filed through the same channel as a real failure, and
two things break at once.

The first is the quiet state. A summary triggered by `if not changes and not fetch_errors` can never
fire while the future page is unpublished, which is most of the year. The monitor therefore reports
"something is wrong" continuously, and its silence — the signal that actually carries information —
becomes unreachable by construction.

The second is the reader. Every report carries an entry under "Fetch errors" that is not an error.
A reader who learns that the section contains one routine non-event skims it, which is exactly how a
real moved-or-deleted page gets missed. The cost is not the noise; it is that the error channel
stops being read.

**Why:** the defect is invisible from inside the probe. Each 404 is correctly detected, correctly
recorded, and correctly rendered. Nothing is broken at any single step, so a test of the fetch
path, the recorder, or the renderer passes. Only the composition is wrong, and only against the
question "can this thing ever report that nothing is wrong?"

**How to apply:** give the expected absence its own name and its own section, and derive the
exempt set from the SAME expression that adds the probe, never from a hand-written list — a year
then gains members and loses its exemption on the same day, with no second place to update. Keep
the exemption as narrow as the probe: a 404 on any resource that is supposed to exist stays as loud
as before. Pin it with a positive control that reproduces the old behaviour (the identical 404 on a
non-speculative resource still reports), because without that control a passing
"nothing-was-reported" test is also passed by a monitor that reports nothing at all. Pin the clock
rather than reading it, and assert the exemption moves across the period boundary.

Ask of any monitor: **what input makes this say "all clear", and can that input occur?** If the
answer names a condition that holds for only part of the year, the all-clear is decorative.

Measured 2026-11-26 in `your-university_scheduler`: `watch_catalog.py` probed next academic year's cohort
page every run. Two filed drift issues, #88 and #100, each carried `cohort-2027-28` as a fetch
error; the page was simply unpublished, with the current-year control answering 200 and the
registrar's own index linking exactly four cohort pages and naming no 2027 anywhere.

Related: [[a-deliberately-exempt-member-breaks-every-population-guard]] ·
[[an-exclusion-set-must-not-include-the-catch-all]] ·
[[absence-needs-a-probe-that-could-see-presence]] ·
[[a-guard-must-be-satisfiable-not-just-failable]]
