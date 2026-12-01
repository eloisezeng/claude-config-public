---
name: a-subset-run-is-not-a-suite-run
description: Re-running only the specs a fix touched leaves every OTHER guard unexercised against the finished artifact; the last full run can predate the whole arc
metadata:
  type: feedback
scope: global
---

A fix round verified by re-running only the specs it touched proves nothing about the guards it
did not run. Those guards last saw the artifact at whatever commit the last FULL run covered —
which, across a long convergence arc, can be the first hour's code. The gap is invisible from
inside the loop: every round reads green, because every round is asking a narrower question than
the one before it.

**Why:** measured on the your-web-app card-reveal arc. The last full Playwright run was at 17:42, an
early commit; the following four hours were subset runs of `ballot-geometry` only. The finished
screen violated the app's OWN spacing rule — sibling `<section>`s 24px apart against a 32px floor —
and `geometry.spec.ts` caught it deterministically at all four viewports the first time the whole
suite ran again, five commits later. `e2e/spacing.ts` was byte-identical between the branch point
and `origin/main`, so the rule was not new and no merge introduced it: nothing had simply looked.
The same run also exposed a test that passed alone and failed under parallel load — a class a
subset run structurally cannot see, because the load is the trigger.

**The sharpest sub-case: the files NAMED after the thing you changed are not the files that READ
it.** Measured 2026-11-09 on the your-other-project rebrand-buyers arc. A task added one member to
the derived `LANE_REGISTRY`, ran the five test files whose names are about that registry, and all
five were green — while a sixth file, which hand-types the registry's RENDERED label taxonomy as a
list, had been red since that commit. Proved by control rather than inferred: stashing the next
task's work and re-running gave the identical 1-failed/25-passed. The five guards check the
registry's SHAPE; the red file checks what the registry PRODUCES, and nothing in its name says so.
So after joining a derived set, grep for who QUANTIFIES over that set's output — a hand-typed
restatement of a derived list is the thing a shape guard cannot see.

**How to apply:** run the FULL suite at the LAST commit of an arc, never only at the first, and
treat the last full-suite SHA as a tracked fact — if it is not HEAD, the arc is not verified.
Budget one full run per fix round's close, not per arc. When main has moved, run it on the MERGED
tree, since neither side was tested against the other. A subset run is a debugging tool; it is
never the evidence a change is green. See [[verify-claims-against-artifacts]] and
[[close-the-reviewed-head-gate-by-measuring-identity]].
