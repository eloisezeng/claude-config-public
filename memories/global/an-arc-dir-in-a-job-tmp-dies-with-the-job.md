---
name: an-arc-dir-in-a-job-tmp-dies-with-the-job
description: a codex-converge arc dir under $CLAUDE_JOB_DIR/tmp is deleted with the job, so the ledger that gates round 1 vanishes at the first handoff
metadata:
  type: reference
  scope: global
---

`codex-converge` documents its arc as `ARC="$CLAUDE_JOB_DIR/tmp"`, and that is correct only for an arc
one seat finishes.
The arc directory holds `jobs.jsonl`, and `jobs.jsonl` is where the **round-1 preflight gate** reads
its record from — so a job dir cleaned up with its job takes the gate's evidence with it, and the
successor is refused `RC_GATE` at round 1 for a preflight that was paid for and recorded.
The per-round prompts, verdicts and the arc's `make-prompts.py` go the same way.

So: the moment an arc might outlive one seat — which is every arc you dispatch a successor for — move
it somewhere durable and write the ABSOLUTE path into the handoff. In this repo that is
`.review-rounds/<date>-<arc>/`, which the project instructions already name as the home for
review-round kits and which travels with the branch.

Moving it is not enough on its own, because a copy proves nothing about the gate still opening:
delete the copied `jobs.jsonl.lock` (a stale lock travels too) and then run the gate's own predicate
dry, with a control — `loop.preflight_of(arc)` must return a record, `loop.preflight_decision(1,
True, 0, track)` must return True, and the same call with `has_preflight=False` must return False.
Without that second call the check is unfalsifiable. See [[a-guard-must-be-satisfiable-not-just-failable]]
and [[a-declared-gate-command-may-never-have-been-run]].
