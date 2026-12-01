---
name: an-arc-directory-in-a-job-tmp-dies-with-the-job
description: a convergence arc, ledger or any multi-session artifact store placed in $CLAUDE_JOB_DIR/tmp is deleted when that job is deleted, and codex-converge DEFAULTS the arc there
metadata:
  type: feedback
scope: global
---

`$CLAUDE_JOB_DIR/tmp` is cleaned up when its job is deleted, so anything a LATER session must read
may not live there — and `codex-converge`'s own documented default is `ARC="$CLAUDE_JOB_DIR/tmp"`,
which makes the trap the path of least resistance rather than a mistake you have to make.
A handoff that says "reuse the arc at `$HOME/.claude/jobs/<other-job>/tmp`" is pointing the
successor at a directory the predecessor's job owns and can take with it.

**Why:** the loss is silent and arrives mid-flight. Measured 2026-11-02: job `2a992483`'s `tmp` was
emptied at 17:19 while three review lenses were reading a snapshot worktree inside it. It took the
preflight record (which gates round 1), `outcomes.jsonl` holding all 18 of the previous stage's
finding dispositions, the per-arc prompt generator, the settled-facts block, every probe script,
and the panel's three in-flight verdicts. The `git worktree list` entries survived as `prunable`
stubs pointing at nothing, and the only clue was `tail` reporting "No such file or directory" for a
launcher log written twenty minutes earlier. Nothing warned, and the running codex processes I then
found belonged to a different session's arc entirely.

**How to apply:** site an arc under `~/.claude/ops/arcs/<arc-name>/` — durable, outside every job,
beside the lane ledger that already outlives sessions — and pass `--arc` explicitly. Commit the
artifacts that are CONCLUSIONS (the spec, the plan, the measured numbers with their queries) to the
repo, so a lost ledger costs a re-run and never a re-derivation; after such a loss, re-record the
preflight from the handoff's own progress log rather than buying a second critique, since the
accepted points are already written down. Check `ls <arc>` before trusting a ledger gate to have
grandfathered anything, because a gate reading an empty ledger refuses rather than passes, which is
the one part of this that fails closed. Related: [[ops-lane-ledger]],
[[a-deleted-bg-job-survives-in-its-transcript]], [[verify-claims-against-artifacts]].
