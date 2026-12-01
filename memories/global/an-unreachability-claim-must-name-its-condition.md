---
name: an-unreachability-claim-must-name-its-condition
description: An unreachability claim is one you will also PRODUCE — a docblock's is usually true at one parameter value only, and your own passive probe's is the adversary's behaviour left undriven; name the condition and act as the subject
scope: global
metadata:
  type: feedback
---

A comment saying "this branch is already unreachable" is a CLAIM, not a measurement, and the next
reader generalises it: a review lens will declare the guard dead and recommend restructuring
production code around it, and the guard's own test will have been written only for the stated case.
Such a claim is almost always true at ONE parameter value and false elsewhere, because whoever wrote
it reasoned from the default.

So name the CONDITION in the sentence ("unreachable at shift 0"), test both sides — a direct table
for the state the condition makes unobservable, and an OUTCOME test through the production entry
point for the state where it is live — and when a reviewer's finding turns out to rest on the claim,
fix the claim everywhere it is written in the SAME round as the finding's disposition, because the
doc is what will mislead the next lens.

Reproduce before you act: a lens's "this mutation survives" is a prediction, and arming the mutant
is cheap. Measured on one arc: a `low`-severity finding said forcing one argument to a constant survived the
suite; it was killed by two existing tests. Refuting it found the repository asserting in three
places — a production docblock, a test docblock and the converged spec — that a guard's negative
case was unreachable. It holds only when one input offset is 0; at any non-zero offset the
same arithmetic leaves the computed length positive, and without the guard the output gains a row
that should not exist. Accepting the lens's recommendation would have restructured live
production code to make a guard testable that was already load-bearing and already tested.

A claim you PRODUCE is the same class, and the probe is where it goes wrong: when the question is
"can the adversary reach this state?", the probe must ACT like the adversary, not merely advance the
clock. A probe that drives only time measures a PASSIVE subject, and the error direction is a false
"unreachable" — which reads as a major finding, gets written up, and sends a wrong decision to the
person who can least check it. Ask what the subject DOES that makes the state reachable, and do that
in the fixture.

Measured on one arc: asked whether a "10 rounds averaging under 8 s" automation signal could ever
fire, I drove the fastest room the product allows — every skippable card skipped the instant it
appeared, the phase minimum set to its floor — and measured 10,000 ms against the 8,000 ms
threshold, concluding the rule was dead and drafting the owner a three-option decision about her own
binding threshold. The probe had never SUBMITTED anything. A scraper submits instantly, and the
engine cut the phase deadline to zero on the completed quorum: the real number was 50 ms, a factor
of 160 inside the threshold. The whole finding was my fixture sitting idle. The mechanism that made
it fast — a quorum-completion early-advance — was in no spec section, so the fixture recipe became
the artifact worth writing down, with the warning that omitting the submission inverts the answer.

Related: [[codex-parallel-lenses-beat-serial-rounds]] (reproduce a claim before acting; a
code-vs-document mismatch names a fact and never which side is wrong),
[[a-surviving-mutant-may-mean-the-property-is-unobservable]] (the mirror case),
[[a-subset-run-is-not-a-suite-run]].
