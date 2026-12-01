---
name: a-mutant-whose-effect-is-a-skip-survives-every-row
description: A mutant that makes code SKIP rather than answer survives every row that calls it, because a skipped row is green — raise the skip as a failure
metadata:
  type: feedback
scope: global
---

A mutant whose effect is a SKIP survives every row written to pin the thing it skips, because a
skipped row is green and no assertion in it ever runs.
The shape is a guard or resolver that used to `pytest.skip` (or return a sentinel the harness treats
as "not applicable") and whose fix is to ANSWER instead.
Two rows that call the fixed function directly, asserting what it answers, read as a kill when you
imagine them and as nothing when you run them: restoring the skip makes the rows skip, and
`N passed, 2 skipped` is not a failure.

**How to pin it.** Wrap the call in a helper that catches the skip and re-raises it as an
`AssertionError` naming why a skip is the defect — `pytest.skip.Exception` is the class — and assert
through the helper, never through the bare call.
Then re-arm the mutant and read the FAILED list: the kill must name your rows.

**Why it hides.** Every other mutant in a battery turns a passing assertion into a failing one, so
the instrument (a failure count, a FAILED list) is calibrated for that.
A skip moves the row out of both buckets, and the summary line changes from `13 passed` to
`11 passed, 2 skipped`, which reads as a quieter run rather than a weaker one.
Measured 2026-11-22: a per-stage declaration's two new rows survived the mutant restoring the skip
they existed to forbid — 41 passed, 2 skipped — and killed it, 2 failed, once the helper existed.

This is the mutation-battery twin of [[a-skipped-file-makes-a-green-run-a-different-measurement]]:
there a skip shrinks the SET a green run measured, here it shrinks the set a mutant was judged by.
See also [[a-surviving-mutant-may-mean-the-property-is-unobservable]] — ask that question second,
because this one has a cheaper answer, and [[absence-needs-a-probe-that-could-see-presence]].
