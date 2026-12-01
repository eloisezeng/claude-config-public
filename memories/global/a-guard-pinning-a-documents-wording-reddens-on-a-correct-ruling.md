---
name: a-guard-pinning-a-documents-wording-reddens-on-a-correct-ruling
description: A repository guard asserting a requirement's exact phrasing turns red on the design ruling that moves it; re-point the clause's stale half and make it pin more, never exempt it
scope: global
metadata:
  type: feedback
---

A guard that asserts a requirement contains an exact phrase makes that phrase an EXECUTABLE
CONTRACT, so the first correct design ruling that changes what the requirement says fails the
guard — on a document line, with no code defect anywhere, which reads exactly like a careless
edit and invites the two worst repairs: deleting the clause, or widening it until it passes.

Settle it by reading what the clause is NAMED for, because a guard clause usually pins one
decision and carries the requirement's surrounding prose along with it. Keep the half that
states the decision, re-point only the half your ruling moved, and make the new phrases pin
MORE than the old ones did, so the repair strengthens the guard rather than relaxing it.
Then run a CONTROL that forces the opposite answer: break the new pin by hand and require the
guard to fail. Without that control the repair is indistinguishable from an exemption.

Measured 2026-11-30 in `your-extension-project`: `scripts/check-2026-11-28-decisions.py`'s clause "the fork
ancestry read is bounded too" required R-285's line to contain both `at most 20 links of it in
one read` and `say whether more follow`. S-87 ruled that the read answers a three-word ending
instead of that boolean, because "whether more follow" is unanswerable at an ancestor the
reader may not read. The BOUND was the clause's subject and was unchanged, so the repair kept
it, replaced the boolean phrase with `say why the links stop` plus all three ending words, and
proved the pin live by deleting one word from the requirement, which failed the guard.

The sibling trap is the ORDER: fix the guard in the same change as the ruling. A guard left red
for one commit is indistinguishable from unfinished work, and the next session reaching for
`--no-verify` is how the clause dies.

Related: [[a-guard-must-be-satisfiable-not-just-failable]],
[[a-verification-checklist-can-name-the-pre-change-string]],
[[codex-parallel-lenses-beat-serial-rounds]], [[a-contradiction-finding-frames-a-false-binary]].
