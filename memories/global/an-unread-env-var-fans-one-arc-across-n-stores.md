---
name: an-unread-env-var-fans-one-arc-across-n-stores
description: A tool's env-var name is a claim until you read the tool's own resolution — loop.py reads CC_ARC and no ARC, so an ARC= prefix is a silent no-op that falls through to a per-session default and scatters one arc's ledger across one store per session
scope: global
metadata:
  type: reference
---

A variable you set for a tool is not a variable the tool reads.
When the name is wrong the call does not fail: it falls through to the tool's DEFAULT, which is usually derived from the current session or directory — so every session gets its own store, each one internally consistent and plausible, and the fan-out is invisible from inside any single session.

**The measured instance.** `~/dotfiles/claude/skills/codex-converge/loop.py`'s `arc_dir()` reads `--arc`, then **`CC_ARC`**, then `$CLAUDE_JOB_DIR/tmp`. There is no `ARC` variable anywhere in it.
Six successive handoff sessions on one arc each wrote `ARC=/Users/.../jobs/15af3e6f/tmp python3 … loop.py run`, and every one of them silently wrote to its own job directory: `jobs.jsonl` existed in SIX separate arc directories (33, 28, 68, 40, 24 and 28 lines).
One session recorded the symptom honestly — "the run logs land under the DISPATCHED session's own job dir, not under `$ARC`" — and did not find the cause, so five more sessions inherited it.
The findings ledger survived only because `loop.py finding report` was run with the same wrong prefix and read as `total 0`, which is what finally prompted reading the resolution.

**Why it matters more than a misplaced log.** The arc directory is where the round gate lives: the preflight record that unblocks round 1, and the findings-with-outcomes that prove no round is left open. A fanned-out arc has no single store that can answer "is this arc's round 1 paid for", and the per-arc profile history that `optimize-the-loop-unprompted` depends on is not recoverable after the fact.

**How to apply.** Before relying on any env var a tool consumes, grep the tool for the name and read the fallback chain — one grep, and it is the only way to tell a no-op prefix from a working one, because both exit 0.
Detect an existing case by COUNTING the stores rather than inspecting one: `ls -d <root>/*/tmp/jobs.jsonl | wc -l` over the candidate directories, where anything above 1 for a single arc is this bug.
A zero reading from a per-arc report is this bug before it is an empty arc.
This is the [[enumerate-the-transforms-between-authoring-and-use]] class with the environment as the transform — the artifact that ACTS is not the one you authored — and the companion to [[namespace-run-artifacts-per-arc]], which covers collisions INSIDE one arc dir where this covers one arc becoming N.
