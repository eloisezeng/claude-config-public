---
name: a-symptom-read-from-a-stored-artifact-describes-its-writers-code
description: A handoff's symptom quoted from a stored output artifact (a saved record, a cached response, an approved golden) is a measurement of the code version that WROTE it, so re-run today's producer over that artifact's stored INPUT before building against the symptom — the numbers reproduce exactly and still describe a past commit.
metadata:
  type: feedback
  scope: global
---

A stored output artifact is frozen at its writer's version. Every number you read out of it is
therefore a measurement of a past commit, and it reproduces perfectly today, which is exactly what
makes it convincing. Before accepting an inherited symptom stated in such numbers, find the artifact's
stored INPUT and run the CURRENT producer over it. That is one command and it is the difference
between fixing the defect and building against one that is already repaired.

**The tell is that the brief usually contains the warning and the symptom in different sections, and
does not notice they are about each other.** Measured 2026-11-25 on `your-project`: a handoff stated "the
bar grid does not restart at the song seam — no `barStart` within 1 µs of the seam at 29.98 s, median
bar spacing 0.740 s before and 2.660 s after", every figure read from a saved `record.json`, and the
same handoff warned two sections later that "a gate that reads the STORED `barStarts` would refuse
forever because the stored record does not move when the code does". Running the merged code over
that record's own `accepted.beats` showed `cut_indices` `(81,)` already unioned into the stretch
boundaries, `count_phrases` already returning TWO phrases, and the rendered 8-counts already breaking
at the seam. The count restarted; the objective's headline claim was about the writer.

The repair is not to distrust the numbers — they were right — but to re-aim them. Re-running the
producer turned one vague "does not restart" into two sharp defects with named causes (a global
4-beat minimum applied to a per-piece metrical unit, and a count 1 one beat late), which is work the
successor could start from instead of re-deriving.

Related: [[an-inherited-environment-fact-is-a-stale-measurement]] is the same error about a probe
rather than a product artifact, and [[verify-claims-against-artifacts]] is the converse duty.
[[a-load-time-migration-can-move-a-row-into-a-deleted-population]] is the sharper version, where the
consumer never judges the stored shape at all.
