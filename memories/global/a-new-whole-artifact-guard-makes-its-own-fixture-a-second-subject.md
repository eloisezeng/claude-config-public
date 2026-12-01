---
name: a-new-whole-artifact-guard-makes-its-own-fixture-a-second-subject
description: A guard quantifying over a population DERIVED from the whole artifact is enforced on the checker's own fixture too, and its fail-closed branches fire there FIRST — so the degenerate fixture, not the real artifact, is what decides whether the guard can ship, and the tempting repair disarms it everywhere
metadata:
  type: feedback
scope: global
---

When you add a rule to an existing checker that quantifies over a population the rule DERIVES from the artifact
("every pair of groups that share a file", "every contended file has one owner"), the checker's existing test
FIXTURE becomes a second subject of that rule.
The fixture was written to exercise the OLD rules, so its population is almost always degenerate: one member, or
zero shared members, or no table at all.

The fail-closed branches therefore fire on the fixture before you ever reach the real artifact, and the whole
existing suite reddens on a rule that is correct.
**The tempting repair is to let the degenerate population through** — skip when the population is under two, pass
when no member is contended — and that same branch then makes the guard vacuous on the real artifact the day
somebody narrows it.
`[[a-guard-must-be-satisfiable-not-just-failable]]` is the general form; this is the shape it takes when the
guard is new and the fixture is old.

**Extend the FIXTURE until its population is non-degenerate, and keep every fail-closed branch.**
Compose the fixture's copy of the rule's vocabulary FROM the constants the rule reads — a header, a marker
phrase — never by retyping it, or the fixture passes while the real rule says something else
(`[[a-mention-is-not-a-property]]`).
The extended fixture is then the guard's positive control, which is the thing a tracked-artifact mutant cannot
be: a mutant proves the guard can FAIL, and only a fixture carrying a full population proves it can PASS on
something you authored to be correct.

Measured 2026-11-30 on `scripts/check-plan.py`: the fixture held two tasks, F-1 and G1-1, which gave a surface
population of ONE group and no file listed twice, so three fail-closed branches fired at once.
Extending it to four tasks across three surface groups, with one file listed by all three and one by two, let
the fixture exercise every branch; the twenty mutants armed against it afterwards each failed with their own
named message, and five more armed against the tracked plan read their deleted rows back OUT of the plan rather
than spelling them, so they stay armed when the plan's contents move.
Expect the extension to move every COUNT assertion already in the file — "two tasks parsed" became "four tasks
parsed" — and read those as the extension's own census rather than as breakage.
