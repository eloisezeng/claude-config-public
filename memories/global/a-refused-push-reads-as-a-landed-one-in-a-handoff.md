---
name: a-refused-push-reads-as-a-landed-one-in-a-handoff
description: A pre-push gate is often the FIRST full-suite run, so an inherited "committed and PUSHED" can be a refusal hiding a red; only git ls-remote answers
metadata:
  type: feedback
scope: global
---

Where a repository's `pre-push` hook runs the suite, **the push is the first full verification** —
so a branch whose commits never left the machine is a branch whose suite never ran. That makes the
inherited sentence "committed and PUSHED" the exact place a full-suite red hides: the hook refuses,
`nothing was pushed` is printed to stderr among a minute of check output, and the predecessor writes
its own checkpoint from the launch rather than the outcome.

Measured 2026-11-25 on `your-project`: a checkpoint read "`HEAD` = `git ls-remote …` = `6b2778a` (the push
exited 0)" while the remote still read the reviewed `56dffa7`. The refusal was
`REQUIRED AND FAILED web · unit tests`, and the red was one row asserting a complete published body
in the shape a producer had deliberately stopped sending — invisible to every per-file run the fix
round did (`[[a-subset-run-is-not-a-suite-run]]`).

**How to apply.** Never carry a "pushed" claim forward: run `git ls-remote origin <branch>` against
local `HEAD` as an act-time measurement (`[[verify-claims-against-artifacts]]`,
`[[an-inherited-environment-fact-is-a-stale-measurement]]`). Read the push's OWN exit status with
`ec=$?` captured immediately — a `;`-joined line or a pipe into `tail` reports the last component's
status, which is how exit 1 reads as 0 (`[[a-control-must-match-the-probes-shape]]`). When such a
hook refuses, its summary table names a CHECK and no assertion, so it is a fail-open report: re-run
the named suite directly for the failing test's name rather than diagnosing from the table
(`[[a-tail-window-is-not-a-failure-report]]`). Once it is green, the successful push IS the evidence
the suite ran on the exact head, so quote its numbers rather than running the suite a third time.
