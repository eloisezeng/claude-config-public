---
name: a-deliberately-exempt-member-breaks-every-population-guard
description: adding a resource a deploy deliberately does not replace reds every guard that quantifies over the whole population, and it reds a GOOD deploy
metadata:
  type: feedback
scope: global
---

The moment you add a member that a process deliberately SKIPS — a machine with no process group
that `fly deploy` leaves alone, a table excluded from a migration, a file outside a formatter's
glob — every guard phrased "ALL of X did Y" starts failing, and it fails on a CORRECT run. Before
creating such a member, grep for the guards that quantify over its population and ask which of them
can still be true; the search term is the population, not your new thing, which does not exist yet.

**An ORDINARY new member does this too, and that is the common case.** The exempt member is the
sharpest instance, not the only one: any guard that pins a hand-written count, a golden file or an
allowlist over a swept file set reds the moment a feature adds a member to that set, and it reds
after the feature is already correct. Measured 2026-11-12 in `your-other-project`: one new API route
and one new browser spec reddened three guards at once — an unexplained-query-site allowlist, a
derived-roots golden (29 against 30), and a fail-closed `toHaveLength(20)` over the route files —
while 4,137 tests passed around them. Before pushing a change that ADDS a file, grep for the guards
that enumerate the directory it lands in; each one owes an entry, a regenerated golden or a moved
count with its reason written beside it. A scoped test run cannot see any of this, because every
such guard is a file you did not touch (`[[a-subset-run-is-not-a-suite-run]]`).

**Why:** the failure arrives as a product alarm about a healthy system, and it arrives on EVERY
subsequent run, so it also masks the real failure the guard existed to catch. Measured 2026-11-03:
creating the archive relay (no process group, pinned image, by design never redeployed) made the
deploy smoke check report `imageFromAnotherCommit` naming the relay while the app machine correctly
ran the merge's tag — and `gh run watch --exit-status` exited **0** on that run, so only the STEP
conclusions showed it. A second fault came free: `fly ssh console` with no `--machine` could now
land on the new machine, so a probe that had always had one plausible target died as
`heartbeatUnreadable`. An alarm opened on an issue and would have stayed red on every deploy.

**How to apply:** exempt on the LIVE PREDICATE that makes the member exempt (its process group, its
absence from the glob), never on its name alone, and require BOTH facts so a member that gains the
property is judged again. Pin the exemption with refusal tests in both directions — a differently
named member with the same property still faults, and the real population member on a bad value
still faults — because an exemption that swallows the real case is worse than the fault it removes.
Derive any "which one is the real member" answer from the same predicate rather than writing an id
down: that also fixes every sibling probe that was relying on there being only one candidate.
Related: [[a-mention-is-not-a-property]], [[an-exclusion-set-must-not-include-the-catch-all]],
[[watch-the-run-you-triggered]].
