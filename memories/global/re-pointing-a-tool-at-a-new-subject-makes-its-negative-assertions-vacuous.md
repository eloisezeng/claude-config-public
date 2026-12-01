---
name: re-pointing-a-tool-at-a-new-subject-makes-its-negative-assertions-vacuous
description: Aiming an existing checker at a NEW subject satisfies every assertion expecting null, empty, zero or false, because the subject's total absence satisfies them; fix it at the reader so an empty match names itself, and prove it both ways against the old subject.
metadata:
  type: feedback
scope: global
---

When a task says "point this checker at the new thing", the dangerous half is not the assertions
that break. It is the ones that pass.

Every assertion whose expectation is `null`, `[]`, `0`, `false`, `""` or "not present" is satisfied
by the new subject not being there at all. The reader finds nothing, answers the empty value, and
the assertion gets exactly what it wanted. The tool reports agreement about nothing and the
re-point reads as finished.

Measured: `scripts/verify-mockup.mjs` was re-aimed from a version-1 mockup to an approved
replacement. Its first line of output was
`PASS  screen 01 draws no corner before there is a change` — its reader returned `null` for an
absent `#r1 .corner` and the assertion wanted `null`. Only the SECOND assertion failed, and it
failed by dying on a missing global rather than by disagreeing, so the run's one visible PASS was
the false one. A control against the mockup it was written for passed all 23 assertions, which
proves the tool was not broken: it was aimed at a subject that no longer governed anything.

**Fix it at the READER, not at each assertion.** An empty match answers `"ABSENT: <selector>"`, so
the assertion fails and names what was missing instead of agreeing with its absence. Then run a
CENSUS of the element families first, before any comparison, so a page that draws none of them
cannot agree with an assertion about nothing.

**Prove it BOTH ways, which is the only reading that separates a working re-point from a vacuous
one.** Against the new subject it must pass; against the OLD subject it must fail loudly. Measured
after the fix: 25 PASS and exit 0 against the new subject, and 19 FAIL with 11 of them naming the
absent selector and exit 1 against the old — where the predecessor had printed PASS for that same
substitution.

Two things travel with this. MEASURE every value out of the real subject before you assert it,
rather than copying the numbers from the requirement and hoping: doing that is what found a
requirement that had assembled one claim from two different components and cited the subject for
both. And give the tool three distinct exit codes with one meaning each — agreement, disagreement,
and "no such subject" — because a missing subject reported as a disagreement is the same confusion
one level up.

Related: [[a-presence-assertion-passes-on-the-apps-own-fallback]] ·
[[absence-needs-a-probe-that-could-see-presence]] · [[a-count-only-assertion-cannot-name-what-is-missing]] ·
[[a-guard-must-be-satisfiable-not-just-failable]]
