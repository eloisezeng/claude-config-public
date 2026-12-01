---
name: repairing-an-over-strong-promise-writes-another-universal
description: A fix that replaces a false universal claim with a true-sounding one is itself a universal, and the fix's own new test covers only the state that motivated it
metadata:
  type: feedback
scope: global
---

A finding that says "this sentence promises something the product does not do" is almost always
answered by writing a NEW sentence, and the new sentence is almost always ANOTHER UNIVERSAL — a
promise quantified over every state, repaired only in the one direction the finding named. The fix
reads as careful because it is grounded in a measurement, and the test shipped beside it measures
exactly the state the finding was about, which is the one state the new claim is certainly true in.

Measured: a privacy page said that choosing "Start empty" meant "no plan of yours is stored at all",
which is false after one ordinary edit. The repair said "the edits you make from then on while
signed in are saved to this planner's own server", and the browser row shipped with it chose Start
empty, made one edit and watched the `PUT` land. The next review round found the exception in one
pass: a two-device conflict leaves the session signed in with `mirrorStatus: "paused"` and arms no
write until the student chooses which plan to keep — a reachable state the suite ALREADY exercised
elsewhere, in a file the fix had just edited.

**How to apply.** When you repair an over-strong claim, ask whether the repair is also universal; if
it is, enumerate the states the product's own suite already covers for that surface BEFORE asserting
the new claim, because the exception usually has a test already and the fix's author is the one
person not looking for it. Then write the claim with its condition in it rather than as a bare
universal. Two corollaries about the guard you ship beside it:

- A regex requirement that stops at the clause's VERB pins a prefix, so the OBJECT carrying the
  claim can be reversed while the assertion passes: `edits you make … are saved` is satisfied by
  "…are saved only in this browser". Extend every copy requirement through its object, or assert the
  whole clause.
- A fixture that already fixes the value your assertion reads cannot prove the code chose it. A
  programmed `version: 0` makes `X-Plan-Version: 0` pass for an implementation that always replaces
  the absent version with `0` — see [[a-fixture-helpers-default-pins-the-swept-axis]] and
  [[plan-assertions-need-reachable-alternatives]].

Three of four findings in that round were direct answers to questions the round's own prompt asked
about the fix — "is the new sentence now too STRONG", "is the version an accident of the fixture",
"which reachable CORRECT implementation would this sequence assertion refuse". That is the prompt
working, not carelessness: a fix round's review must interrogate the FIX's new claims rather than
re-litigate the finding it closed — [[a-round-that-strengthens-tests-needs-its-own-review]].
