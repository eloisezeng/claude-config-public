---
name: a-progress-write-quarantines-the-panel-it-reports-on
description: Any tracked write during a review panel quarantines every lens, so the progress record an unattended objective demands is itself the writer — run lenses on a frozen snapshot worktree instead
metadata:
  type: feedback
scope: global
---

The rule "wait for the LAST lens to exit before fixing anything" names the REVIEWED ARTIFACT, and that
spelling is too narrow: `loop.py`'s reader lock quarantines a lens whose TREE moved, not whose subject
moved. So a commit to a file no lens is reading quarantines all of them just as thoroughly — and the
commonest such write is the one an unattended handoff objective explicitly orders ("record progress back
into that file as you go, so a stall is legible"). The two instructions collide, and the collision is
invisible until a verdict arrives at `<out>.tree-moved`.

Measured 2026-11-28, arc `your-extension-project-comment-mode` round 1: three lenses launched at `76418f68`; a one-file
commit to `docs/handoff-comment-mode.md` (named by no lens, in a repository where the reviewed files were
`docs/specification.md`, `CONTEXT.md`, `scripts/rules.py` and `docs/design-decisions.md`) landed mid-panel
and quarantined the trace lens's complete, schema-valid, correctly-pinned 4-finding envelope.

**How to apply:** run every review lens against a FROZEN snapshot — `loop.py snapshot --arc "$ARC" --track T
--round N --repo <worktree> --sha <SHA>` prints a detached worktree at `<arc>/wt/<sha12>` that nobody
writes — and point the lens there, which is lever L1's whole purpose and removes the conflict rather than
scheduling around it. Where you did not, keep the progress record OUTSIDE the reviewed tree (the arc
directory) until the panel exits. And read a `TREE MOVED` quarantine for what it is: a statement about
PROVENANCE, not about the verdict — the findings inside are claims you must reproduce by hand anyway, so
recover the envelope and never re-buy the round. Related: [[a-panel-fix-quarantines-the-lenses-still-reading]],
[[optimize-the-loop-unprompted]].
