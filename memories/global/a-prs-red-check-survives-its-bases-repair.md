---
name: a-prs-red-check-survives-its-bases-repair
description: "GitHub re-evaluates a pull request's checks when the PULL REQUEST changes, never when its base does — so a PR red only because `main` was red stays red after the repair merges, and armed auto-merge waits for ever"
metadata:
  node_type: memory
  type: reference
  scope: global
---

A concluded check run is a fact about a commit, and nothing re-derives it when the base branch moves. So the sequence "`main` is red → every PR inherits the red → the repair merges" leaves each inherited red **exactly where it was**, with `--auto` armed and nothing left to fire on. Waiting is the failure mode: the queue cannot help, because a pull request whose own required check is red never enters it.

Measured 2026-11-17, your-other-project: PR #612 sat with `test + typecheck (shard 1/3)` = `failure` at its head; the repair merged as a new `main`; #612's checks were untouched minutes later, `mergeStateStatus` flipping only from `BLOCKED` to `UNKNOWN` to `BLOCKED` while the rollup stayed red.

**How to apply.** Re-run the failed jobs only — `gh run rerun <run-id> --failed`, after listing the run's job conclusions so you know exactly which jobs that is — rather than the whole run, which re-bills the green ones. Then say plainly what that re-run actually verified: **it runs the pull request's own tree**, which does not contain the repair, so if the repair was to a test the re-run exercises the UNFIXED test and its green is whatever made it flaky in the first place. The verified run is the **merge-group** one, which tests the PR on top of the new base. Where rebasing or merging the base in is cheap, prefer it — but a branch carrying a range-pinned artifact (a `convergence.json` that must stay the last commit) cannot take a new commit without invalidating its own gate, and then the re-run is the only door.
