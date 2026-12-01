---
name: a-flat-run-log-is-a-reasoning-block-not-a-dead-child
description: Settle a long-running child's liveness from the pid it wrote into its own runlock, never from whether its log grew
scope: global
metadata:
  type: feedback
---

A reasoning model at high effort writes NOTHING to its run log between tool calls, so "the log has not grown in N seconds" is evidence about its current thought, not about its life.
An inherited rule phrased as "two size samples 30 seconds apart; a flat log with no verdict file is a dead run" therefore licenses a relaunch of a working child, and the relaunch costs money and can collide with the live run's own output path.

**The decisive probe is the pid the tool already wrote down.** `run-codex.sh` records it at `<name>.run.log.runlock/pid`, and `ps -o pid,ppid,etime,command -p "$(cat .../runlock/pid)"` plus a one-line sweep for its children answers in one call.
Read the size samples as a second opinion afterwards, never as the verdict.

**Why:** measured 2026-11-29 — a plan-review lens's log sat at exactly 736,164 bytes across three samples spanning 67 seconds with no verdict beside it, which the inherited rule called dead, while `ps` showed its `run-codex.sh` at pid 91413 and its `codex exec` child at 7m15s of elapsed time; the verdict landed minutes later.
A predecessor had also reported `pgrep -fl "run-codex\|codex exec\|codex "` printing nothing while both lenses were demonstrably working, which is a pattern-quoting artifact and not a fact about the processes: a plain `ps -eo pid,ppid,etime,command` listing found all four of them at once.
So a negative `pgrep` is not an absence proof here either — `[[absence-needs-a-probe-that-could-see-presence]]`, and the related session-side rule is `[[liveness-ages-from-the-last-turn-not-file-mtime]]`.
