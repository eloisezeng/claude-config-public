---
name: a-contradiction-finding-frames-a-false-binary
description: "A review finding that says two statements cannot both hold offers only the two fixes the document contains — weaken A or abandon B — because a lens reasons over the document and the term that keeps both is usually absent from it; reproduce the mechanism in CODE and hunt the third term, which sits in a function no finding cited"
metadata:
  node_type: memory
  type: feedback
  scope: global
---

A review finding of the form "A and B are in the same document and cannot both hold" names a real FACT and offers a FALSE BINARY.
Its recommendation will be "weaken A" or "abandon B", and so will the second lens's, because both lenses reason over the document and **the term that keeps A and B together is the one the document does not contain**.
So the finding's remedy set is bounded by the artifact's own vocabulary, which is exactly the vocabulary that produced the contradiction.

**Reproduce the mechanism in the CODE, in stages, and hunt the third term.**
Stage the change so each half can be measured alone: you are looking for which expression actually moves the observable, and the answer is routinely a constant or a bound in a function no finding cited.

Measured 2026-11-18, the your-project repo's count-block spec. Two independent lenses (HIGH 0.98 and HIGH 0.99, both citing one line) found that the spec's "no click moves" invariant contradicted its own rule that a count-numbering change alters which beats are counted. Both recommended the same binary: restate the invariant with an exception, or abandon the period change that caused it. Running the real `countGrid` over all nine settings in three staged variants showed:

- the `firstPosition` change ALONE already moved clicks, which falsified the spec's own premise that it could not — the anchor chooser scores candidates THROUGH `firstPosition`, so changing a displayed number changed a choice;
- the full change lost a dancer's clicks at two of nine settings, one of them on a section start;
- the loss came from a clamp in a THIRD function (`leadingPartialRun`'s `segmentLength - 1`), which neither finding mentioned. Under the new numbering that clamp's own stated justification moves from the segment length to the eight-count, so the bound becomes `ANALYZER_RUN_COUNTS - 1`. With that one constant corrected the clicked-beat set was byte-identical to base at **all nine** settings and the invariant survived whole.

**The third term is not always a constant — it can be WHERE the code sits.**
Measured 2026-11-24, the buyer-search merged-prompt spec. The same shape appeared with no arithmetic in it at all: the spec required the spend WRITER to ship and run first with the READER enforcing only once the writer had a non-zero share, while another section shipped the whole feature DARK behind a grant of 0. A process review and a correctness lens independently found the contradiction (HIGH 0.97), and both framed it as the same binary — relax the dark gate, or drop the populate-before-enforce ordering. Both are wrong, and the resolution moved no value: site the writer at the SHARED call seam (the one `ai_cost` booking every research leg already passes through) instead of inside the gated leg. The writer's population becomes the traffic running in production today rather than the dark leg's zero traffic, both halves ship in one deploy, and nothing observable changes. **Generalise it: a feature-flagged or dark rollout combined with any populate-before-enforce ordering is SELF-STARVING by construction — the flag suppresses the very writes the enforcement waits for — and the third term is a seam UPSTREAM of the flag, not a weaker flag or a weaker ordering.** Ask "which writes does the gate suppress, and is there a shared seam the gate does not cover?" before accepting either recommendation.

The third term cost eleven minutes of measurement in the first case and one grep in the second, and no amount of document review could have produced either: a spec is a claim and only the code is an artifact.
Record the finding's outcome as `fixed` against the fact while saying in the note that the DIRECTION went against both recommendations, so the next reader sees that the panel was right about the defect and wrong about the remedy.

Related: [[codex-parallel-lenses-beat-serial-rounds]] (reproduce before acting; a mismatch names a fact, never which side is wrong), [[verify-claims-against-artifacts]], [[a-plans-test-and-its-implementation-are-two-claims]].
