---
name: a-fixture-satisfying-both-clauses-pins-neither
description: "a guard refusing on `A || B` tested with the ONE fixture that satisfies both reads green with either clause deleted, so each clause's mutant SURVIVES and the assertion pins nothing — build a fixture per clause satisfying exactly one, assert in the same fixture that the other clause is FALSE there, and expect the natural fixture to be the both-at-once one"
metadata:
  node_type: memory
  scope: global
  type: feedback
  originSessionId: 69d6f3d4-f90e-41b7-8083-eba118deebcd
  modified: 2026-11-26T04:20:00.000Z
---

A guard that refuses on more than one condition — `if (readOnly || row.history) return;`, `if
(!flag && !override)`, any disjunction — is several claims wearing one `if`. The fixture that
reaches it most naturally satisfies ALL of them at once, because the conditions usually travel
together in the real world: a term the registrar has awarded is read-only AND its rows are marked
as the registrar's work. That fixture makes the refusal observable, so the assertion passes and
reads as coverage.

It is not coverage. Delete any single clause and the fixture still refuses, because a sibling
clause still holds. **Every clause's mutant SURVIVES**, and nothing in the diff, the coverage
report or the test's own name says so. The test proves the disjunction is non-empty and says
nothing about any member of it.

**Why:** a `SURVIVED` here is routinely misread as "the property is unobservable" and labelled
away, which is the one disposition that permanently retires the question — the property is
perfectly observable, just not by the fixture that was built.

**How to apply:**
- Before writing the fixture, COUNT the clauses and plan one fixture per clause.
- Each fixture satisfies EXACTLY ONE clause. Finding the input that satisfies one and not the
  others is the whole work, and it is usually a stored or legacy shape rather than a live one
  (a row saved by an older build, a record whose owning stage has since been removed).
- In the same fixture, assert POSITIVELY that the other clauses are false there — a sibling that
  does NOT get refused. Without that, the fixture may be satisfying the clause you meant to
  exclude and you cannot tell.
- Arm one mutant per clause and require each to be killed by exactly ONE named assertion.
- Where no reachable input isolates a clause, keep it and say so AT THE SITE with the measurement
  and the reason it stays — a clause mirroring a sibling's gate earns its place even unobservable,
  because dropping it makes the two scopes disagree on the first input that parts them. Record
  that a labelled mutant which later DIES means the label was wrong.

Measured 2026-11-26: a draw gate `readOnly || s.history`, tested through the obvious
transcript-owned-term fixture, had its `s.history` mutant SURVIVE a 33-assertion suite. A second
fixture — a STORED row marked as the registrar's in a term nothing shadowed, so the term stayed
editable — killed it with exactly one failure, and the sibling-draws-a-switch assertion is what
proved the refusal was the row's and not the term's.

Related: [[a-surviving-mutant-may-mean-the-property-is-unobservable]] ·
[[a-new-first-guard-retires-the-old-ones-coverage]] ·
[[supplying-a-missing-precondition-makes-negative-assertions-real]] ·
[[a-filter-applied-twice-needs-a-disagreeing-fixture]] ·
[[plan-assertions-need-reachable-alternatives]]
