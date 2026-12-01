---
name: a-completeness-guard-counts-a-convenience-copy-as-a-member
description: a guard that derives its population by scanning a directory counts a tool's own duplicate output as an unaccounted member, so it refuses while nothing is actually missing — hash before you believe it
metadata:
  type: feedback
  scope: global
---

A completeness guard that derives its population by SCANNING A DIRECTORY is making a claim about files, never about records, so a second copy of an accounted artifact reads as an unaccounted member and the guard refuses while nothing is missing.

**Why:** the guard cannot tell a record from a copy of a record.
Tools routinely leave both: a runner writes its output where you asked, and the ledger copies that output into its own store under its own naming, so the same bytes exist twice and only one of them is the record.
The refusal is then phrased as an accounting failure ("N artifacts are named by no ledgered row"), which reads as work nobody registered, and its suggested remedy registers the copy a SECOND time — inventing an entry for something already accounted.

**How to apply:** before accepting any "named by nothing" refusal, take two measurements.
Ask whether the rows exist at all, by reading the ledger's own store rather than the scanned directory.
Then hash every file the guard named against the store's copies and report `only in A`, `only in B` and DIFFERING as three numbers — identical bytes mean the guard found a copy, and the fix is to move the copy out of the scanned path, leaving a README that records the identity and why it moved, so the next reader does not restore it.
Most such guards offer that route themselves, in a clause easy to skim past ("or move a file that is not a record out of <dir>"); read the whole refusal, because its second branch is usually the honest one.
Measured 2026-11-27: `loop.py converge` refused an arc for three verdicts "named by no ledgered review", and all three were byte-identical by sha256 to the ledger's own copies under `verdicts/`, with a `kind: review` row already present per track — moving the duplicates gave CONVERGED with no row added.
Related: [[a-closed-round-cannot-accept-a-retrospective-row]], [[two-copies-agreeing-by-name-may-differ-by-content]] — the converse case, where equal names hide unequal bytes.
