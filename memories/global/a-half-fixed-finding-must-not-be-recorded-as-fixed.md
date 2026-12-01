---
name: a-half-fixed-finding-must-not-be-recorded-as-fixed
description: A finding split into a pure-rule half and a wiring half is unrecordable until the wiring lands, because close-round passes over any row that carries an outcome
metadata:
  type: feedback
scope: global
---

A review finding whose remedy splits into a PURE RULE and the WIRING that consumes it tempts a
recorded outcome at the halfway point: the rule is landed, tested, mutation-verified and pushed, so
every mechanical signal a seat has — a green test, a killed mutant battery, a clean tree, a
verified push — says `fixed`. Record it there and the finding leaves the open set for ever, because
`close-round` passes over any row that already carries an outcome, and the half that was never
built has no artifact left pointing at it.

**The test is the finding's own ACCEPTANCE SENTENCE, read against the product and not against the
diff.** Quote it, and ask whether it is true of the running code. One measured instance: a `high`
finding's sentence was "adopt on a genuinely empty browser, present an explicit choice when both
sides hold plans, restore every account-backed field the rendered planner reads, and refuse PUTs
until reconciliation finishes." The rule deciding all four outcomes shipped with 102 assertions and
six killed arity-preserving mutants, and every clause of that sentence was still FALSE of the page,
which called nothing. A half-fixed finding recorded as fixed is worse than an unrecorded one.

**Say so explicitly in the hand-off, with the reason**, or the next seat reads an unrecorded row as
work nobody started and re-derives the half that is already done. Name the landed half by commit,
name what the recorded outcome is waiting on, and leave the ledger count unchanged.

Related: [[record-the-review-row-before-closing-the-round]] ·
[[a-closed-round-cannot-accept-a-retrospective-row]] ·
[[a-precondition-guard-cannot-gate-the-last-step]] ·
[[eval-clauses-are-code-not-prose]]
