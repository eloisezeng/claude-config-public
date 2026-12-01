---
name: an-inherited-predicted-killer-test-is-an-unrun-claim
description: A handoff naming the test that will kill a mutant has not run it; the separating case usually lies in a parameter the production caller never varies
metadata:
  type: feedback
scope: global
---

A handoff, plan or review that names a mutant AND the existing test that will kill it has run neither against the other.
Arm the mutant and read the result before believing the pairing: the predicted test is usually about the production PATH, while the mutant changes a function's answer only for an input that path never supplies.

**Why:** the prediction is written from the rule's intent, and two implementations of one rule agree on every input the current callers produce.
Measured 2026-11-27: a handoff named a Verified-badge mutant ("read the grant AT the current version rather than the latest grant") and the R-155 test that would kill it.
That test grants version 1, publishes version 2 and asserts the badge is gone — and BOTH readings answer null there, because neither finds a grant on version 2.
The mutant SURVIVED a 65-mutant battery whose other 64 died.
The two readings differ only when a grant exists at a version that is NOT the one being asked about, which is what the function's own `currentVersion` parameter is for and which the only production caller never passes, since it always passes `max(version)`.

**How to apply:** when such a mutant survives, do not weaken the mutant and do not call the property unobservable until you have asked which INPUT the two readings disagree on, then checked whether the function's signature already admits it.
A parameter production pins to one value is the usual answer, and a test that varies it pins the function's own documented contract rather than today's caller — the next caller (an archive page, a report, a backfill) is the one the mutant would break.
Expect the same shape in the other direction: two further mutants in that battery needed a fixture that could see them at all, because `4` and `5` give 4.5 under both a mean and a rounded-tenths string, and a plural rule is only visible for a count of exactly one.
Pair this with `[[a-surviving-mutant-may-mean-the-property-is-unobservable]]`: unobservable is the verdict you reach AFTER naming the disagreeing input and finding no signature that admits it, never the first reading.
