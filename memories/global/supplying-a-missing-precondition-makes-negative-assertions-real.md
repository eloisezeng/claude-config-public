---
name: supplying-a-missing-precondition-makes-negative-assertions-real
description: a class fix that supplies a precondition a suite was silently missing also converts every test asserting the NEGATIVE outcome from a tautology into a real test — census those separately, because the fix's own green run cannot show them
metadata:
  type: feedback
  scope: global
---

When a product gains a precondition (a row must be listed, a record must be approved, a flag must be
set) and a batch of tests goes red because no fixture supplies it, the obvious repair is one class fix
at the shared fixture install site. That repair is right, and it does **two** things, only one of
which the red tests show you.

**The tests asserting a ZERO or a FALSE were passing on the missing precondition, not on the rule they
name.** They read their zero from the unmet precondition, so they would pass against any
implementation at all. The class fix turns each of them back into a real test. Enumerate them BEFORE
you apply the fix, as the intersection of "asserts a negative outcome" with "its fixture does not meet
the precondition", and say what each one's green now means — their passing afterwards is evidence
about the product that it was not evidence about before. Measured: a class fix at one fixture site
unlocked 16 red scenarios and silently repaired 3 passing ones whose zeros came from the unavailability
rather than from the menu-block and core-exclusion rules they assert; nothing in the fix's own green
run named those three.

**The class fix also has an EXCEPTION, and you find it by reading each member's stated REASON, never
by the fix succeeding.** One member's claim IS the behaviour the precondition removed — in its own
words, in the `why` beside the assertion — and the class fix would make it green while deleting its
subject, which is worse than weakening it. The repair is to RE-SITE it onto the input where the old
claim is still the product's rule (here, the one term whose schedule is borrowed, where absence
carries no information), prove the siting with a TWO-SIDED control on the same fixture (official term:
`0/3u`, nothing credited; borrowed term: `9/3u`, the course credited), write the adjudication beside it,
and name the tests that pin the removed behaviour so the move leaves no gap.

[[fix-the-class-not-the-reported-instance]] · [[absence-needs-a-probe-that-could-see-presence]].
