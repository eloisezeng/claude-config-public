---
name: batching-launches-into-one-shell-untracks-them-all
description: launching N background runs from ONE backgrounded shell converts N harness-tracked tasks into zero, so the panel becomes unwaitable exactly when a handoff needs it
metadata:
  type: feedback
scope: global
---

Launching a panel of parallel runs by looping `nohup … &` inside ONE backgrounded Bash call
converts N harness-tracked tasks into ZERO.
The harness tracks the call, not the children, so the call exits in two seconds and reports success
while every real run is an orphan with `ppid=1`: no completion notification arrives, `Yield` has
nothing to wait on, and the only way left to observe the panel is a poll you have to write yourself.

**Why:** the saving is illusory and the cost lands at the worst moment.
One call per launch is N tool calls instead of one, which is the whole of what batching buys — and
each of those N is what makes the run waitable.
Measured 2026-11-19 on a codex-converge arc: three spec lenses launched one-per-call each produced
a `<task-notification>` and were waited on with `Yield`; four plan lenses launched from a single
`nohup` loop produced none, and the seat was retired minutes later with four verdicts in flight and
no way to tell a survivor from a corpse. The successor inherited "settle their liveness by two
log-size samples and `lsof`, then re-run any dead track" — work that did not need to exist.
It also re-breaks [[delegate-waits-must-be-harness-tracked]] through the back door, since the wait
was harness-tracked right up until the launches were batched.

**How to apply:** give every background run its own tool call, even when launching a panel of four,
and keep `run_in_background` as the mechanism rather than `nohup … &` inside one call.
Reserve a single backgrounded shell for a single long child whose completion you want reported.
Where a run genuinely must outlive the launching seat, say so explicitly and hand forward the
instruction to RE-RUN it, never a pointer to a result that may never exist —
[[an-inflight-verification-dies-with-its-seat]].
Before any dispatch, ask what is in flight: a panel you cannot `Yield` on is a panel you cannot
hand off either.
