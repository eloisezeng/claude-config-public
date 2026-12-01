---
name: a-producers-self-check-is-unobservable-until-its-input-breaks
description: A mutant deleting a producer's own assertion survives every outcome test while its inputs are correct, so arm the PAIR and pin the self-check's intent by a direct call
metadata:
  type: feedback
  scope: global
---

A producer that ASSERTS what it just did — a migration reading its own constraint back, a writer re-reading its row — has a self-check no outcome test can see.
Deleting it changes nothing while every input is correct, so its mutant SURVIVES the whole suite, and that is not a weak test: it is a property with no observable.

**Why:** the self-check's value is not the constraint, which the real data already satisfies; it is WHERE a future wrong input is named — at the producer, naming the table, instead of three layers later as a column name in an artifact that already shipped.

**How to apply:** arm the PAIR, never the self-check alone.
One mutant breaks the input the check guards (a rebuild body losing its `not null`): the self-check throws, so the kill proves the check fires.
A second deletes BOTH: now the covering invariant downstream must kill it, which proves the outcome test covers the constraint without the check.
Then pin the self-check's INTENT with a direct call — a wrong input handed in, the throw asserted, and a control with the right input through the same call — which usually means EXPORTING the producer, with its docblock saying it is exported for that case and that nothing else calls it.
Record the surviving-alone measurement beside the fix, because an inherited "the migration test will kill it" prediction is an unrun claim ([[an-inherited-predicted-killer-test-is-an-unrun-claim]]) and this one was wrong.

Measured 2026-11-30 in `your-extension-project`: `rebuildWithRequiredKey`'s own `notnull`/`pk` assertion survived all four boot-path cases; the paired mutant died on the covering invariant; the direct case gave it one named killer, 6/6.
