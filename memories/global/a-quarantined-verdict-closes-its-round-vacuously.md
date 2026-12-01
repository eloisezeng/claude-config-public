---
name: a-quarantined-verdict-closes-its-round-vacuously
description: "A review round whose verdict was quarantined by a tree move closes with no complaint, because the quarantine leaves no findings to count AND no unreadable path to refuse on — count the snapshotted verdicts against the tracks you launched before believing any close"
metadata:
  node_type: memory
  type: feedback
  scope: global
---

`loop.py close-round` refuses while any finding carries no outcome, and it refuses again when a verdict "cannot be read" — "Unknown is not zero, and zero is the one value that would make the requirement vacuous".
Both refusals are correct and neither one fires for a QUARANTINED verdict.
A tree move at read time writes the envelope to `<out>.tree-moved` and the loop keeps no copy under `<arc>/verdicts/`, so the track contributes **zero findings to count and zero unreadable paths to refuse on**.
The gate is satisfied by the absence of its own subject.

**Measured 2026-11-02** on a three-lens panel: `<arc>/verdicts/` held exactly ONE file, panel-b's, while panel-a and panel-c had `.verdict.json.tree-moved` beside their logs.
Panel-b refused the close until every finding carried an outcome under the verdict's own `<lens job name>#<index>` ids, so ids I had invented (`b#0`) were recorded as strays and the round stayed open — the gate working.
Panel-a and panel-c closed on the first attempt, printing nothing, and a `high` finding was among what they did not check.
The control, over the gate's own pure function in both directions: `outcome_coverage([], [])` returns `([], [])`, so the gate PASSES, while `outcome_coverage(['panel-c-r1#0'], [])` returns `missing=['panel-c-r1#0']`, so it REFUSES.
The difference between a track that was fully dispositioned and one that was never read at all is invisible at the close.

**What to do.** Count the SNAPSHOTTED verdicts against the tracks you launched, by name, before believing any close — `ls <arc>/verdicts/` beside the track list is the whole check, and a track missing there closed over nothing.
Read each quarantined envelope and file its findings by hand under the ids the envelope itself uses; the close will not ask you to.
Never read a silent close as a dispositioned round, and never report the round as a PASS on it.

This is the same mechanism as [[a-review-snapshot-is-not-insulated-from-a-sibling-git-op]] and [[a-panel-fix-quarantines-the-lenses-still-reading]], reached one step downstream: those two say how the quarantine happens, and this one says that the gate meant to catch the consequence cannot see it — [[a-guard-must-be-satisfiable-not-just-failable]] · [[absence-needs-a-probe-that-could-see-presence]] · [[a-precondition-guard-cannot-gate-the-last-step]]
