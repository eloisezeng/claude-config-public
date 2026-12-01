---
name: a-counter-both-branches-raised-merges-to-one-raise
description: When two branches each raise the same count by one for different reasons, every resolution that keeps one side ships a number that is wrong for the merged tree
metadata:
  type: feedback
scope: global
---

A count that two branches each raised by one, for different reasons, is wrong on BOTH sides after the merge.
Taking either side ships one increment where two are owed, and a union of the two hunks ships the same single number with two comments explaining it.
Resolving such a hunk means re-deriving the value for the merged tree, which no side of the conflict contains.

The tell is two conflicting hunks that assert the SAME literal while their comments name different causes.
Read the comments, not the numbers: identical numbers with different reasons is this class, and it looks like agreement.

Fold both comments into one that names both causes, and add the per-item NAME assertion beside the count — a count alone cannot say which of the two additions went missing, which is the next conflict's defect.

**Why:** git compares text, so two branches writing the same digit look like they agree, and a count is exactly the shape where agreement on the text means disagreement about the world.

**How to apply:** when a conflict hunk's two sides assert the same literal, ask what each side was counting; if the causes differ, the merged value is the sum of the deltas, and the suite on the merged tree is what confirms it.

Measured: two branches each took a control count from 14 to 15 — one for a Lyrics row, one for a "Make a new copy of this Template" button — so the merged page drew 16 and both sides' hunks said 15.

Related: [[a-ratchet-lands-into-a-tree-that-kept-growing]] · [[merge-clean-is-not-merge-correct]] · [[a-union-resolution-can-duplicate-one-reworded-rule]] · [[a-count-only-assertion-cannot-name-what-is-missing]]
