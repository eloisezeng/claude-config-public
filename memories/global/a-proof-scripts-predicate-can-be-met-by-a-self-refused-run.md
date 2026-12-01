---
name: a-proof-scripts-predicate-can-be-met-by-a-self-refused-run
description: A script that arms a mutant and greps the subject check's failures for its own name is satisfied by a run the check REFUSED as unmeasurable — tag those refusals, demand a named symptom, and exit on a third code so a retry is bounded and neither verdict is recorded
scope: global
metadata:
  type: feedback
---

A script that proves a check can see a defect arms a mutant and asserts the check fails.
Its predicate is almost always "a failure mentions this check", because a bare non-zero exit could be any other row.
**That predicate is also satisfied by a run the check refused as UNMEASURABLE**, because a good check's non-vacuity refusals are written in the same vocabulary and land in the same failure list as its verdicts.

The two cases are opposite and look identical to the script.
A caught defect means the mutant is observable.
A refused reading means the instrument never got into the state where the mutant could show, so the mutant could have been anything at all — including nothing.

Measured 2026-11-29: a browser scenario was re-run with a retired code path armed, and its three failures were "YouTube never hid its control bar, so the boxes below were not read in the state a person looks at", "the strip did not move when the pointer arrived (432 both times), so this reading does not exercise the defect at all", and "YouTube never auto-hid its bar, so the second way the strip leaves the pointer was not measured".
Every one of them contains the check's name.
The proof script would have recorded that run as proof its mutant was seen.
The browser's own flakiness — a page that sometimes renders no control bar — made this the common case, not the rare one.

The repair has three parts, and the first is in the CHECK, not the script.

1. **Tag the refusals at their source.** Give every "I could not take this reading" failure its own prefix (`hover check (unmeasured):` beside `hover check:`). The check already knows which of its failures are judgements; nothing downstream can recover that distinction from prose.
2. **Demand a SYMPTOM, not a name.** Require the verdict to name what the mutant actually does (`is yellow anyway`, `is still yellow`), so an unrelated judgement failure cannot satisfy it either.
3. **Exit on a third code for unmeasured.** It is neither a pass nor a fail. A bounded retry driver that stops on 0 and on 1 is not re-rolling for green, because only the unmeasurable case loops — say so in the script, or the next reader will read the loop as that defect.

Beside this sits the reason the mutant needed re-pointing at all.
**A mutant's discriminating power expires when the product adopts the behaviour that mutant distinguished.**
The same arc narrowed a paint to the area a press reaches, which happened to be the area the browser's own `:hover` already covers (a pseudo-element takes part in hit testing, so the element it belongs to hovers across the whole thing).
The old mutant — restore the CSS rule — then produced an identical page, and the check exited 0 with it armed.
Re-point the mutant at something the current product genuinely refuses, and write the measurement that retired the old one INTO the script: a passing proof script reads as evidence, and nothing in it otherwise says which of its mutants still mean something.

Related: [[a-mutant-must-arm-where-the-consumer-reads]] · [[a-surviving-mutant-may-mean-the-property-is-unobservable]] · [[a-guards-mutation-anchor-is-source-text-your-change-can-delete]] · [[a-fix-that-aligns-a-grid-retires-its-tests-discriminating-power]] · [[absence-needs-a-probe-that-could-see-presence]]
