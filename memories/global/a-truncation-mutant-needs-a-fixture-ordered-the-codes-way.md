---
name: a-truncation-mutant-needs-a-fixture-ordered-the-codes-way
description: A fixture built to kill a "stops after the first element" mutant must order its members the way the CODE iterates, not the way the fixture lists them
scope: global
metadata:
  type: feedback
---

A fixture written to defeat a TRUNCATION mutant (`for x in items[:1]`, `next(iter(...))`, "compare only the first") must order its members the way the CODE iterates them, which is rarely the order the fixture lists them in.

Measured 2026-11-22 (your-project analyzer, saved-songs stage 1, round-1 panel item 13).
A review found that every check fixture in a comparison suite was n=1, so a mutant restricting the comparison to `sorted(was)[:1]` survived all 130 tests.
The repair was a two-check fixture with the first check held fixed and the second moved — and the mutant SURVIVED AGAIN, because the fixture named its moving check `eight-counts` and its fixed one `gaps`: the code iterates `sorted(was)`, so the truncation kept `eight-counts`, the very check that had moved.
The fixture had pre-seeded the answer it was written to measure, and it read as a correct two-member fixture in every review.

**Why:** "first" belongs to the consumer, not to the fixture. A list, a dict's insertion order, a `sorted()`, a `set` and a database's unordered scan each name a different member as first, so a fixture that reasons about its own ordering is measuring nothing. The failure mode is silent: the mutant survives, the fixture looks right, and the surviving mutant reads as "the property is unobservable" rather than as a defect in the fixture.

**How to apply:** read the consumer's iteration expression before building the fixture, and place the member that MOVES where that expression puts it last. Then pin the ordering as data the test can check, not as a fact in a comment — the member names as module constants with an assertion that the moving one still sorts (or indexes) last, so a later rename fails loudly instead of letting the mutant quietly survive. Re-arm the mutant after the repair: the whole class is "the second attempt at the fixture looks right and is still blind".

Related: `[[a-fixture-helpers-default-pins-the-swept-axis]]`, `[[an-expectation-composed-from-the-subject-cannot-see-its-defect]]`, `[[a-surviving-mutant-may-mean-the-property-is-unobservable]]`, `[[plan-assertions-need-reachable-alternatives]]`.
