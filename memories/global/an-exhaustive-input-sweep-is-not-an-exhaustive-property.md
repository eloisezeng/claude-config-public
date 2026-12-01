---
name: an-exhaustive-input-sweep-is-not-an-exhaustive-property
description: A property test that sweeps every input in a small space carries the authority of exhaustiveness about INPUTS and says nothing about whether its properties pin the answer; a partition needs maximality, not just a cover
metadata:
  type: feedback
  scope: global
---

A property test that enumerates EVERY input in a small space — all 255 subsets of an 8-element
set, every pair under a bound, every bitmask — reads as settled, and the count it prints
(`checked == 255`) is the thing a reviewer and the author both look at. That count is a claim
about INPUTS. It is no claim at all about whether the asserted properties pin the answer, and the
two are completely independent: a sweep over every input can pass for a wrong implementation at
every one of them.

**Why:** the properties that come to mind first are the ones a wrong answer also satisfies.
Measured: a function partitioning indices into runs delimited by excused indices was swept over
all 255 excusal subsets of 8 positions, asserting disjointness, coverage of every survivor, and
contiguity WITHIN each returned run. None of the three forbids an EXTRA boundary. An
implementation returning every survivor as its own singleton satisfies all three in all 255 cases
— verified by evaluating the three properties against that wrong partition directly. The missing
property was MAXIMALITY: a boundary may fall only where an excused index or an end of the span
is, which is asserted as "the index before a run's first is excused or out of range, and the index
after its last is excused or out of range". It was observable rather than cosmetic, because the
consumer dropped singleton runs from its comparison, so an extra boundary HID a bad ratio and a
grid that should have been refused would have passed.

**How to apply:** for any sweep, ask what a DELIBERATELY wrong implementation would return and
evaluate the asserted properties against it by hand before trusting the sweep — that evaluation is
cheap, and it is the only thing that separates property completeness from input completeness. For
a partition specifically, a cover plus disjointness plus per-element contiguity is never enough:
the shape of the elements must be pinned too (maximality, or an independently derived expected
partition). Then arm the wrong implementation as a mutant and require the sweep to kill it; a
sweep that passes for your own counterexample is a sweep whose count was the only thing working.

Related: [[a-count-only-assertion-cannot-name-what-is-missing]] ·
[[plan-assertions-need-reachable-alternatives]] · [[a-strengthened-assertion-needs-its-own-mutant]] ·
[[a-guard-must-be-satisfiable-not-just-failable]]
