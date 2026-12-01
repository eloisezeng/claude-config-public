---
name: a-panel-fix-quarantines-the-lenses-still-reading
description: "In a parallel-lens panel, fixing the first verdict's findings while other lenses are still reading moves the tree under them and quarantines complete verdicts — wait for the last lens to exit, then fix the round as one batch"
metadata:
  node_type: memory
  type: feedback
  scope: global
---

In a parallel-lens panel, **wait for the LAST lens to exit before fixing anything**, then fix the round as one batch.
Read-only lenses do not block each other, which is why they run panel-wide — but YOU are a writer, and editing the reviewed artifact the moment the first verdict lands moves the tree under every lens still running.
Each of those exits 5 and quarantines a verdict it had already finished writing.
An UNTRACKED artifact is the sharp case, because it moves the tree with no commit to notice: HEAD never changes, only the content, so nothing in the usual places looks wrong.

**Why it is recoverable, and why that is not a reason to relax.**
A quarantined envelope is a statement about PROVENANCE, not about the findings in it — and you must reproduce a reviewer's claim against the live artifact before acting on it regardless of how the verdict arrived, so the round can be salvaged by hand with nothing re-run and nothing re-paid.
Do not read that as "the quarantine does not matter": the recovery is hand work nobody needed to do, and a round whose envelope is quarantined may not be reported as a PASS.
Measured 2026-10-27 on a 594-line plan under three `terra`/`luna` lenses: the traceability lens landed first and its three findings were fixed at once, after which both remaining lenses finished with `rc=0` children and verdicts written on attempt 1, and both envelopes were quarantined `TREE MOVED` with HEAD unchanged (`b9525e88ed6c→b9525e88ed6c`).
The two lost envelopes held one CRITICAL and three HIGHs, every one of which reproduced exactly against the live document and the live code.

The procedure lives in the `codex-converge` skill beside the tree-lock rules; this is the fact that makes it non-obvious — [[codex-parallel-lenses-beat-serial-rounds]] · [[verify-claims-against-artifacts]] · [[enumerate-the-transforms-between-authoring-and-use]]

It is not only the FIX stage. The preflight PROCESS critique runs while you are still authoring the spec it is critiquing, so writing that spec quarantines it on exactly the same rule — measured 2026-11-04: a terra/high critique returned 8 findings (3 high) and the launcher exited 5 with the envelope renamed `<out>.verdict.json.tree-moved`, HEAD unmoved, because a new untracked spec file was written mid-run. Recover it and adjudicate every claim by hand (a quarantine is a statement about PROVENANCE, not about the findings), and read `LAUNCHER_EXIT=5` as this rather than as a failed model run; a bare `ls` for the verdict path reports only that nothing is there.
The one-off critique is the MOST exposed reader of all, because its whole purpose is to run while you are still working, so the natural next step after buying it is the step that kills it — measured again 2026-11-19, where the mover was a COMMIT rather than an untracked write (HEAD `aca4945b715b`→`6f05bca78c00`, child rc=0, 1m18s), which is the same rule with the opposite tell: do not read "HEAD unchanged" as the signature. Either hold the commit until the critique lands, or buy it against a frozen `loop.py snapshot` worktree, which is the only form that is safe to start and then forget.
