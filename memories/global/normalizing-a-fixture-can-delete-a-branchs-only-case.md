---
name: normalizing-a-fixture-can-delete-a-branchs-only-case
description: making every test double behave the way the real thing does removes the case the production branch exists for, so the fix and its own coverage are deleted in the same commit
metadata:
  type: feedback
  scope: global
---

When a fix makes the production code BRANCH on a state, and the same commit changes every test
double to the realistic shape so that state "cannot happen", the branch is left with no case behind
it — the fix and the only coverage of the fix are deleted together, the diff shows no weakened
assertion, and the mutant reverting the fix survives the whole file.

**Why:** the normalisation is correct in itself (a real `Worker.terminate()` does fire `exit`, so a
fake that resolves without exiting is a thing that cannot exist), which is exactly why it reads as
an improvement. The production code still has to answer the impossible-looking state, because
"impossible" is a property of the fake, not of the world.

**How to apply:** after fixing a branch, ask which test now reaches the OTHER side of it, by name.
If the answer is "none, because the fakes were fixed too", keep the realistic default and add ONE
deliberately unrealistic local fake for that branch, saying in a comment that it is unrealistic and
what it is for. Arm the revert as a mutant and require a NAMED fast kill: a 30-second timeout kill
from an unrelated test is collateral, not coverage. Also count the test doubles — an enumeration
claim ("all three fakes now do X") is a measurement, and mine was wrong by one.

Measured 2026-11-14 on PR #603: two of the four HIGHs in one review round were this exact shape,
each a mutant surviving 41 of 41 tests, and in both cases the deleting commit was the fixing commit.
Related: [[a-new-first-guard-retires-the-old-ones-coverage]] ·
[[a-surviving-mutant-may-mean-the-property-is-unobservable]] ·
[[verification-claims-are-earned-per-item]]
