---
name: an-inherited-two-dot-review-range-includes-the-bases-own-work
description: A brief's `git diff A..HEAD` range on a branch that MERGED its base in silently contains the base's own commits, so a scope triage run on it classifies somebody else's pre-existing code as in-scope — derive the range from merge-base (three-dot) and report both counts
metadata:
  type: feedback
  scope: global
---

A handoff or runbook that pins a review range as `git diff <sha>..HEAD` pins it at the moment it was
written. Once the branch MERGES its base in — which a long-lived branch does repeatedly, because the
base moves every few minutes — that two-dot range quietly grows by every commit the base gained,
and nothing in the range's spelling says so.

**The cost lands on the TRIAGE, not on the reviewer.** A lens handed the wide range reports
pre-existing defects at the same severity as the branch's own, and the line-intersection triage that
is supposed to separate them then agrees, because those lines ARE in the range it was given. Fixing
one widens the diff and re-opens the range; declining it is the right answer and the triage no longer
licenses it. Measured 2026-12-01 on one branch: the inherited `b6c7c5e..HEAD` read **106 files /
+6133 / -682**, while the branch's own work was `git diff origin/main...HEAD` = **94 files / +3860 /
-452** — twelve files and 2,273 insertions of somebody else's code admitted as in-scope, because
`b6c7c5e..e8952579` was main's own 35 commits that the branch had merged in two commits earlier.

**How to apply.** Derive the range rather than copying it: `BASE=$(git merge-base HEAD origin/main)`
and diff `BASE...HEAD` (three-dot, which IS merge-base-to-HEAD). Report BOTH counts in the record so
the correction is legible and the inherited number is not simply contradicted. Hand the lenses the
derived SHAs from live `git rev-parse` / `git merge-base`, never a reused prompt fragment, and
require each verdict to echo them back. Where the branch has merged its base, note that the
three-dot range still contains the MERGE RESOLUTION itself, which is this arc's own work and
correctly in scope — the class to exclude is the base's unmerged-into commits, not the resolution.

**Why:** a two-dot range names two points and the diff between them; a three-dot range names a
QUESTION — what did this branch do — and only the second one survives the base moving. Related:
[[a-pinned-review-range-may-contain-already-reviewed-work]] ·
[[triage-review-findings-by-intersecting-cited-lines-with-the-diff]] ·
[[merge-clean-is-not-merge-correct]] · [[an-inherited-environment-fact-is-a-stale-measurement]]
