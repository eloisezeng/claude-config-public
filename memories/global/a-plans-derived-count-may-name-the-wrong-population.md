---
name: a-plans-derived-count-may-name-the-wrong-population
description: "A spec's number derived from the data's own structure can name a different population than the approved design draws, and the screen that settles it is the one showing the feature in its awkward state; implement against the artifact, correct the document in the same commit, and keep every number the wrong one was arguing for"
metadata:
  node_type: memory
  scope: global
  type: feedback
  originSessionId: 9a7e57d7-22c5-4f1a-8e75-2c983ac71c39
  modified: 2026-11-28T20:11:32.449Z
---

A plan that derives a count from the data's own structure ("the Timeline has 118 Intervals, so the bar draws 118 segments") can be naming a different POPULATION than the approved design draws, and nothing in the document can tell you, because the arithmetic is correct and only its subject is wrong.

The tell is that the number was never read off the artifact. It was computed from the input, and the artifact draws something the input does not enumerate.

Resolve it from the APPROVED artifact, never from the plan, when the plan itself says the artifact carries the exact values. A document is a claim; a mockup the user signed off is a decision.

**The screen that settles it is the one showing the feature in its AWKWARD state, not its normal one.** Two of three mockups were consistent with both readings. The decisive one drew the feature mid-rest on a video whose own rest is zero seconds, which means the user had set a rest length and the bar STILL showed one segment per exercise — so a rest is not a segment. A degenerate or conflicting combination is where two readings of a design finally disagree, so go looking for that screen rather than re-reading the obvious one.

When you correct it:

- **Keep every number the wrong count was arguing for, re-derived.** The 118 existed to argue that segment borders cannot be fixed-width. At 60 segments that argument still holds but at different values (21.3 pixels a segment at a 1280-pixel player keeps the designed 3-pixel gap; below an 840-pixel player it must shrink). Dropping the corrected number drops the reason the paragraph was written, and the next session re-discovers the problem.
- **Pin the old number beside the new one** in a test, so the two cannot be confused later: assert both the drawn 60 and the Timeline's own 118.
- **Fix the document in the SAME commit**, in every place that described the old behaviour, and say in the commit which artifact decided it.
- Expect the correction to land on code that already shipped and passed. Correcting a sibling task's output in the round you discover it is cheaper than building the next task on top of it — see [[a-fold-that-adds-a-task-invalidates-a-sibling-tasks-census]].

The same read also VERIFIED an unrelated earlier task for free: the approved screen's bar was drawn in the workout order, and that order matched the alternation the previous commit derived, element for element. An approved design artifact is an independent oracle for any ordering or layout a pure function computes, so check it against what you already built, not only against what you are about to build.

Related: [[a-plans-test-and-its-implementation-are-two-claims]], [[verify-claims-against-artifacts]], [[measure-the-artifact-that-defines-the-deliverable]].
