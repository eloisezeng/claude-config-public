---
name: two-gates-over-one-finding-may-key-it-differently
description: Two checkers that both demand an outcome per review finding can key that finding differently, so satisfying one leaves the other reading every finding as unrecorded
scope: global
metadata:
  type: feedback
---

When two independent gates both require "one recorded outcome per review finding", do not assume they name a finding the same way.
Derive each gate's key from the gate itself, write the outcome in BOTH spellings, and prove each gate passes rather than inferring it from the other.

Measured 2026-11-27 on the your-extension-project specification review: the repo's own `scripts/check-converged.py` keys a finding on the **verdict file's stem** (`completeness#0`, from `docs/review/round1/completeness.verdict.json`), while codex-converge's `loop.py close-round` keys the same finding on the **launcher's job name** (`completeness-r1#0`, and `implementable-r1b#0` for a relaunched lens).
Recording all 39 outcomes in the first spelling left `close-round` reporting "39 of 39 findings carry no outcome", and the stray rows were accepted silently with only a note, so nothing refused — the first gate read green while the second was entirely unsatisfied.
Re-recording under the second spelling cost a whole extra pass over every finding.

Two further traps in the same step:

- The id must come FROM the stored verdict files, never from your own notes: generate the outcome rows by walking the verdicts, so the set cannot disagree with what the gate reads.
- `close-round` succeeding is not the same as the next round's gate passing. The gate also demands a disposition for every TRIGGERED lever, so a probe like "does the round-2 gate pass?" reads "round 1 still open" when the round is in fact closed and only a lever is outstanding. Read the gate's actual message; `close-round` run twice says plainly that the round is already closed.

Related: [[a-declared-gate-command-may-never-have-been-run]], [[record-the-review-row-before-closing-the-round]], [[a-guard-must-be-satisfiable-not-just-failable]].
