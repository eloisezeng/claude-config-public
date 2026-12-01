---
name: a-later-stage-can-break-the-post-condition-an-earlier-one-established
description: A function documented as N ordered steps can have step k+1 silently undo the invariant step k established, and every per-step test still passes
metadata:
  type: feedback
scope: global
---

A pure function whose docstring reads "three steps, in this order, and the order is the contract" has one invariant per step and NO test of the composition's invariant.
Step 2 can establish a post-condition and step 3 can BREAK it, because step 3 was written to satisfy its own rule and never re-asks step 2's question.
Every per-step row stays green, the whole function's own row asserts only what the last step promises, and the violated invariant is the one nobody wrote down as an assertion because it reads as already guaranteed.

**Why:** the tell is a surprising shape in the OUTPUT rather than a failure — two adjacent members of a partition carrying the same value, a sorted list with one inversion, a deduplicated set with two equal members.
Measured: a segmentation's step 2 merged adjacent runs until no adjacent pair was within tolerance, and step 3's absorption recomputed a survivor's median and never re-checked the neighbour on its other side, so four of ten grids came out with adjacent runs at ONE speed — three of them the user's own approved material, one of which (`greedy`, 297 intervals all at 0.54 s) was reported as THREE pieces of music.
Nothing had read the count yet, which is the only reason it was cheap.

**How to apply:** for every step whose docstring states a post-condition, write ONE row asserting that post-condition on the FULL function's output, not on that step's, and quantify it over the real corpus rather than over one fixture.
Repair it by re-running the earlier step's own rule over the later step's output, parameterised by its starting state and never copied — then prove the composition is a FIXED POINT by arguing which direction each step can move the quantity (if both only ever grow a member, one extra pass suffices and no bound is needed).
Before repairing, measure what the repair MOVES: if the offending members' values agree to within floating-point noise, only the COUNT moves and no downstream answer changes, which is what makes the fix safe to take immediately instead of filing.
Related: [[encode-the-invariant-in-the-shape-not-another-guard]], [[a-guard-that-predicts-a-writer-must-be-that-writer-run-dry]], [[plan-assertions-need-reachable-alternatives]].
