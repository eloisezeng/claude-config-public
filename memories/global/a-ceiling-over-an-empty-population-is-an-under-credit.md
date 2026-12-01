---
name: a-ceiling-over-an-empty-population-is-an-under-credit
description: A note or label stating "at most N units of X" reads as a restriction, but if the selector admits zero units of X the defect is the opposite — nothing is over-counted and the entitlement is withheld.
metadata:
  type: feedback
scope: global
---

A row, rule or report whose own text states a CEILING ("no more than 9 units of
HPS 98", "up to 18 units may come from...") invites you to go looking for
over-counting. Measure the CEILING'S POPULATION before you believe the frame:
count what the selector actually admits. Where that count is zero, the ceiling is
inert and the real defect runs the other way — the entitlement the sentence
presupposes is being withheld, and the loud note is what hid it.

Measured: two HPS rows each carried `notes: "<=9u HPS 98"` and selected members
only by a pool tag that `HPS 098` did not have. Each row credited 0 of the 9 units
the catalog grants, so the planner UNDER-credited every student who took the
course. A backlog lane had the item filed as a missing cap, and both the lane and
the row's own note pointed away from the defect. The fix was an ADMISSION (name
the course on the row) with the ceiling kept, not a ceiling.

Two corollaries, each measured in the same window:

* Ask whether the ceiling is REACHABLE at all once admission is fixed. Here the
  course is 9 units and the planner credits a repeated course once, so no fixture
  could offer the row more than 9. A mutant deleting the cap SURVIVED while a
  mutant changing its value from 9 to 3 was KILLED: the cap's value was pinned and
  its existence was not. Say that in the file and rename the test to the property
  it really holds, rather than letting a green arm read as a ceiling pin —
  `[[a-surviving-mutant-may-mean-the-property-is-unobservable]]`.
* A per-item ceiling cannot express a scope-wide one. The catalog's limit was "towards
  the HPS major" while the mechanism ceilings one row, so admitting the course to a
  second row would have stopped enforcing the sentence. Keeping it on one row is
  what made the ceiling sound, and that is a reason to decline a widening rather
  than a detail.

Related: `[[a-rule-that-is-already-true-by-construction-hides-its-defect-upstream]]`,
`[[an-exclusion-set-must-not-include-the-catch-all]]`,
`[[measure-a-lanes-inlet-not-its-enable-flag]]`.
