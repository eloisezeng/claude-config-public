---
name: a-no-code-task-has-no-test-first-red
description: A task whose own plan says "no code" — a compatibility assertion about behaviour that ALREADY holds — has no state in which its test is red and the product is correct, so "write the test, watch it fail" is unavailable rather than skipped; what replaces it is one mutant per assertion-group armed on the production line that group pins, read as the harness's FAIL LIST and never its exit code, plus an in-arm positive control for every absence claim, plus reading a key's PRESENCE with `in` and never by value — and the test file says in a comment that the red was unavailable and where the mutant verdicts are recorded, or the next reviewer files its absence as a defect
scope: global
metadata:
  type: feedback
---

Test-driven discipline assumes a red is reachable: the test fails, the code makes it pass, and the red is the evidence that the assertion can see the behaviour at all.
A **compatibility** task breaks that assumption. Its subject is behaviour the product already has — an old saved plan still reads correctly, a field nothing writes is still absent, a dialog still counts rows rather than counted rows — so there is no state in which the test is red and the product is right.
Asking for a red there wastes a round, and shipping with no substitute ships assertions that could all have been vacuous.

Three things replace the red, and each answers a different way a green assertion can be worthless.

**One mutant per assertion-group, armed on the production line that group pins.** The mutant is the red, taken after the fact. Read the harness's **FAIL list**, never its exit code: a mutant that breaks the page outright also exits non-zero, so a "kill" with zero failing assertions is the fail-open this class hides behind. Attribute each kill — "exactly 3 FAILs, all this row's, and only the one input that should move moved" is a measurement; "the suite went red" is not.

**An in-arm positive control for every absence claim.** "No row gained the field" is satisfied for free by a boot that rewrote nothing, so assert beside it that the boot DID rewrite those very rows in some other way. "This row earns nothing" is satisfied by a reader that was never reached, so put the counted sibling in the same arm. A control that lives in the arm is cheaper than a mutant and catches a different failure: the mutant proves the assertion can fail, the control proves the surface was reachable.

**Read a key's presence with `in`, never by value.** `field: undefined` is a key that an absence-means-X rule reads as X, and a value test cannot tell it from a row that never carried the key.

Then say so in the file. A reviewer who meets a compatibility test with no recorded red reasonably files that as a missing step, so the file's own header states that the red was unavailable, names the three substitutes, and points at where the mutant labels and verdicts are recorded.

Measured 2026-11-25, one such task over a saved-plan boot path: 29 new assertions, 0 production lines, 3 mutants — one killed with exactly 3 failures all belonging to the row it pinned, one with 10 including all 3 of its target's, one with exactly 1.

Related: [[a-mutant-must-arm-where-the-consumer-reads]] · [[absence-needs-a-probe-that-could-see-presence]] · [[verification-claims-are-earned-per-item]] · [[a-fixture-satisfying-both-clauses-pins-neither]]
