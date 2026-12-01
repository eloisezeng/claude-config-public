---
name: a-case-table-clustered-in-one-domain-cannot-see-a-vanishing-term
description: A rule's shared case table is the only oracle a ported implementation has, and rows clustered where one term of the formula is identically zero cannot see that term deleted
metadata:
  type: feedback
scope: global
---

A rule written twice — once in each language, judged against ONE shared case table — gets exactly
as much coverage as the table's rows REACH.
A table can be varied, non-degenerate and still blind, because variety in the INPUT is not variety
in which TERMS of the formula are live.

Measured: a day-number function (Howard Hinnant's `days_from_civil`) carries a
`- floor(year_of_era / 100)` term that is identically zero for every year whose year-of-era is
below 100.
Every valid row of the shared table sat between 2019 and 2031, so deleting that term left the
ported implementation answering every row correctly: the conformance suite passed **17 of 17** with
the mutant armed.
The authoring language's own selftest killed it immediately, on a 6,552-day sweep it ran
independently — which is exactly the trap, because a green selftest beside a green conformance
suite reads as two confirmations of one fact when it is one confirmation and one vacuous row set.

**What to do.** For any formula transcribed into a second language, ask of each TERM "for which
inputs does this term change the answer?", and put a row in that domain.
For a term that vanishes below a threshold, cross it.
Pair every such row with a control two steps away, or the new rows pass for an implementation that
answered the boundary case for the wrong reason: four February crossings answering `yesterday` are
also satisfied by a rule that says `yesterday` for every February crossing, so the two-days-apart
rows in the same Februaries are what make the four load-bearing.

**Where to arm the mutant.** Not where the function lives.
A shared package's own test run can pass with the term deleted, because the case-table sweep is
registered by the CONSUMERS' conformance suites rather than by the package that owns the rule —
see `[[a-mutant-must-arm-where-the-consumer-reads]]`.
Prove the rows are what kills it by running the SAME mutant against the table as it stood before:
survived then, killed now, is the only evidence that the rows carry the weight and not an
assertion that happened to be nearby.

Related: `[[a-fixture-in-a-rules-degenerate-shape-hides-the-rules-absence]]`,
`[[plan-assertions-need-reachable-alternatives]]`,
`[[a-uniform-key-fixture-cannot-measure-a-missing-index]]`.
