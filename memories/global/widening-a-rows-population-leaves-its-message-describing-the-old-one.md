---
name: widening-a-rows-population-leaves-its-message-describing-the-old-one
description: Widening the predicate that routes inputs to a branch leaves every SENTENCE in that branch asserting the old, narrower population — and a test asserting only the verdict cannot see it, because the verdict is the half that was already right
scope: global
metadata:
  type: feedback
---

When you widen the condition that sends inputs down a branch, the branch's **verdict** is what you reasoned about and its **prose** is what you forgot.
Every sentence inside it was written as a claim about the narrower population, and widening the predicate silently converts each one into a claim about inputs it was never true of.
Nothing censuses this: the compiler sees a string, the types are unchanged, and the diff touches only the predicate.

**The test you write with the fix is the one that cannot catch it.**
You assert the new disposition and the new outcome, and both are correct — that is the half you just repaired.
The sentence is a second reader of the same decision, and asserting the verdict says nothing about it.

Measured: a merge gate's absent-capture rule asked "is a reference at stake?" as `accepted is not None`, which was the whole question until a decision made a second field a reference too.
Widening it to either field correctly routed the record the ordinary write path produces, and that record has no accepted baseline — so the message still said "a baseline was accepted for this song" and told her that deleting the folder would discard an accepted result nobody had accepted.
The verdict was right, the merge stopped correctly, and the account of what she was losing was false.
The fix's own new test asserted the disposition and the merge result, so it stayed green.

The remedy has three parts.
**Read the branch's prose the moment you widen its predicate**, asking of each sentence which population it is now claiming.
**Branch the prose too, through the same accessor that decides the population** — never a second spelling of the question, or the two drift exactly as the predicate and the sentence just did.
**Pin each branch in BOTH directions**: the message says one thing and NOT the other, so a later fix that collapses them fails one of the two tests.
Where one direction needs a record the first fixture cannot be (mine needed an accepted baseline, and the accept command accepts every acceptable song in its root), it is a separate test with its own fixture root rather than a second half.

Related: [[a-new-first-guard-retires-the-old-ones-coverage]] · [[moving-an-answer-to-a-new-field-leaves-the-old-guards-reading-unanswered]] · [[a-shared-choke-point-cannot-carry-a-bare-refusal]] · [[assert-complete-message-not-substring]]
