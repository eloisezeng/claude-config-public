---
name: a-rules-only-control-may-live-where-no-mutant-can-reach
description: Splitting a suite into checkout-measuring rows and fixture rows makes the checkout-measuring file unmutatable, so a rule whose only positive control lives there is verified by nothing and its mutant reads SURVIVED as if the test were weak
scope: global
metadata:
  type: feedback
---

A mutation battery runs from a COPY, so every row that measures the real checkout — `git ls-files`,
the real package manifests, the real member list — fails there for a reason no mutant caused. The
correct repair is to narrow the mutatable set to the FIXTURE rows, whose baseline is green. That
repair silently creates a second class of defect: any rule whose only positive control lives in the
checkout-measuring file is now proved in a place no mutant can reach, and its mutant reads
**SURVIVED**. The reading is seductive because SURVIVED is normally a claim about an assertion's
strength, and here the assertion is strong and simply out of the battery's reach.

**The tell is that the surviving mutant's rule has no fixture row at all.** Before touching a test,
ask which FILE holds the rule's positive control and whether that file is in the mutatable set. If
it is not, the verdict says nothing about the rule, and no amount of re-arming will change it.

**The remedy is a fixture row that duplicates the control, not a move.** The checkout-measuring row
is the one that fails when somebody renames a package or deletes a gate, and it must stay. Add a row
driving the same rule over a HAND-BUILT manifest, which is reachable from the copy, and keep both.

Measured 2026-11-30 on a repository-guard arc. A rule reading each package's own manifest to decide
what a test-run member must do had its only control in `real-tree.test.mjs`; three mutants of it
survived until a fixture row with a hand-built manifest existed, and all three were then KILLED.
A second measurement in the same battery is the sibling case: two new fixtures were both written in
one shape that an EARLIER branch of the predicate rejected, so every row stopped before the clause
under test decided and that mutant survived too — see
`[[a-clause-is-unkillable-while-a-sibling-clause-rejects-the-same-input]]`.

Expect the new fixture row to report MORE problems than you predicted, because a hand-built input
usually violates several independent rules at once. When it does, assert every problem and say in the
file why the count is right; the code is the thing that was correct.

Related: `[[a-mutation-harnesss-nonzero-baseline-names-unobservable-rows]]`,
`[[a-copy-dir-mutation-harness-cannot-arm-a-transitive-consumer]]`,
`[[a-mutation-battery-is-bounded-by-the-module-it-ran-in]]`,
`[[a-mutant-must-arm-where-the-consumer-reads]]`.
