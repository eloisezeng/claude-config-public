---
name: a-killed-suites-orphan-refuses-the-next-runs-preflight
description: A suite you kill leaves the server it started holding its port, so the next run's preflight refuses before any test executes and the gate's red is "a step never ran", not a product defect
metadata:
  type: feedback
scope: global
---

Killing a test run does not free what the run started.
A browser-level suite starts its own dev server on a planned port block, and killing the runner leaves that server listening: measured 2026-11-23, `pkill -f "ci-local.sh web analyzer"` left `next dev --port 4600` and its `next-server` child alive under `ppid=1`, from the very worktree the run was gating.
The next run's port preflight then refused with `1 of the 4 planned ports was in use` and the gate reported `FAIL web · e2e` plus `this full run did not verify what it is required to verify` — a red with ZERO failing assertions, after `--plan` had reported every required step runnable minutes earlier.

**Why:** a gate's red is two different facts — a test failed, or a step never ran — and only the second is about the environment.
A `tail` of the log shows the step's name and its non-zero exit either way, so attributing without reading the step's FIRST lines accuses the branch for a listener you orphaned yourself.
The gate was right and loud; the misreading is available only to a reader who skips to the end.

**How to apply:** after killing any suite, sweep for what it started (`pgrep -fl "next dev|playwright|vitest"`, `lsof -nP -iTCP:<port> -sTCP:LISTEN`) and confirm the whole planned block is free before relaunching — a process whose argv names YOUR worktree is yours to kill, unlike a foreign session's browser.
Classify every gate red as `a test failed` or `a step never ran` before naming a cause, reading the step's opening lines rather than the summary.
When a step never ran, re-run the WHOLE gate rather than that step alone, so its own pass-or-fail reconciliation is one artifact at one commit instead of two partial ones.
Related: [[an-inflight-verification-dies-with-its-seat]] · [[a-tail-window-is-not-a-failure-report]] · [[a-jobs-first-failing-step-hides-the-steps-behind-it]] · [[a-retiring-seat-leaves-its-wait-loops-armed]]
