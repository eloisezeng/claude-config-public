---
name: a-finding-may-bundle-a-bound-with-a-speed-remedy
description: A review finding that pairs a correctness bound with a speed remedy is two findings; implement the bound and measure the remedy's premise, which is routinely an unmeasured magnitude
metadata:
  type: feedback
scope: global
---

A finding phrased as one remedy can hold TWO claims with different standards of proof: a
correctness BOUND (nothing limits this, so it can hang for ever) and a SPEED remedy (and it is
slow, so parallelise it). Accept them separately. The bound is a fact about the code and is
implementable from the finding alone; the speed remedy rests on a MAGNITUDE the finding usually
estimated rather than measured, and buying it can cost verification — which this project forbids
outright.

Measure the magnitude before implementing the remedy, and write the decline with the number so the
next round does not re-find it. Measured 2026-11-22 on the your-project analyzer: a lens filed "the gate's
wall clock grows ~30-60 s per saved song, serially, with no timeout anywhere — add a `timeout=` and
shard the per-song tests with `-n auto`". The bound was real and shipped. The remedy's premise was
8-16x off: one real 252-second capture replays in 3.76 s end to end, so a hundred songs is about six
minutes and not an hour, the machine held zero songs so the cost being optimised was zero,
`pytest-xdist` was not installed at all, and `-n` cannot be scoped to one file — adopting it run-wide
would have changed the execution model of ~1,480 tests that share one session-scoped temp root and a
database.

Ask also whether the remedy's structural precondition already holds, because that is often the
whole answer: the per-song tests were ALREADY one parametrized case per song, so they distribute for
free the day a whole-run `-n` exists, and nothing had to be written for that to be true.

**Where the bound lives is its own decision.** A timeout can only be set where the subprocess is
SPAWNED, so a project rule forbidding edits to a contested file forces a choice between the real fix
and a second copy of the command. Declare the overlap with the measured reason — the sibling's only
change in that file was in a different function — rather than duplicating the invocation.

Related: `[[a-findings-stated-radius-is-a-sample-not-a-census]]`,
`[[wall-clock-ceilings-measure-the-machine]]`,
`[[a-git-derived-file-set-cannot-see-an-unstaged-file]]` — a carve-out written in the SAME commit as
the edit it covers reads as stale until that edit is committed, so such a guard's message must name
both halves (not mine / contested by nobody); naming only one sends the reader to a branch that was
contesting the file exactly as the entry claimed.
