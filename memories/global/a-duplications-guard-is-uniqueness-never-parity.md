---
name: a-duplications-guard-is-uniqueness-never-parity
description: A parity assertion over two duplicated tables is NOT a guard for the duplication — the copies are equal on the day you find them, so it passes immediately and pins nothing; the property is that the thing is declared ONCE, asserted as a derived declaring-file set EQUAL to the owner and failing closed on an empty walk, and the collapse direction is the file whose consumers are real
scope: global
metadata:
  type: feedback
---

Two copies of one table, schema, case list, or constant map are found with the same rows in both.
The obvious guard is a parity test: assert copy A deep-equals copy B, so a divergence names itself.
**That guard passes the moment it is written, because the copies are EQUAL — being equal is the normal state at discovery — so it pins nothing and the first thing it will ever catch is a divergence that has already shipped.**
It is also weak in the direction that matters: parity passes for two copies that are both empty, and for two copies that drifted together.

The property worth asserting is that there is ONE declaration.
Derive the set of declaring files rather than naming them, assert that set EQUALS the owner both directions, and fail CLOSED when the walk finds no declaration at all — a walk that found nothing has stopped measuring and reads identical to the property holding.
Parse for the declaration's SHAPE with the project's own parser; a duplicated table is recognised by its type (a mapped type over the call/enum name), not by a string a grep can find.

**Choosing which copy survives.** Collapse onto the file whose copy the real consumers read, not the one that looks canonical. Measured 2026-11-30 in your-extension-project: `INPUTS` and `ANSWERS` existed in `test/support/wire-fixtures.ts` and again privately inside `test/unit/contracts-wire.test.ts`, and the validator proof lived in the test file — so the proof ran over the private copy while every other test used the support copy, which nothing had validated. Importing the support copy into the proof fixed the duplication AND pointed the proof at the rows in use.

**Prove equality before deleting either copy**, as three numbers per table and not as a diff of the source text: only in A, only in B, and DIFFERING, compared with `deepEqual` per key so row counts are inside the comparison — see `[[two-copies-agreeing-by-name-may-differ-by-content]]`. For the wire tables that read 13 keys each side, 0, 0, 0.

**The duplication's written reason expires.** Both of those files carried a comment explaining the restatement ("they are restated here because that file keeps them private and is not this slice's to edit") — true when written, void once one seat owns both files. Read it, say whether it still holds, and delete it in the same commit rather than leaving a comment that justifies a state that no longer exists.
