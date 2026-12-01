---
name: a-share-based-gate-makes-a-fixtures-size-part-of-its-validity
description: A fixture carrying one defect is refused by a SHARE-based gate in front of the thing under test, so derive the minimum population from the gate's own formula before building it.
metadata:
  type: feedback
scope: global
---

A gate that refuses on a SHARE (`defects / population > limit`) makes a fixture's SIZE part of its
validity, and the natural small fixture is refused by a gate the test was not about — so the red
accuses the new code and the diagnosis starts in the wrong place.

**Why:** the share is the ratio, so one defect in a small population is a LARGE share. Measured
2026-11-19 in the your-project analyzer: `gap_gate` refuses on
`missing / (len(beats) + missing) > MAX_MISSING_BEAT_SHARE` (0.03), and a pipeline test for a
one-missing-beat repair was built on the session's ten-second click track — twenty beats, so one
hole is a share of **0.05** and `detect_beats` REFUSED the grid before the repair under test was
ever reached. The failure read `1 place in the song have a missing beat ... largest gap 2.00 times
the usual`, which is the gate's own vocabulary and says nothing about the repair.

**How to apply:** before building the fixture, invert the gate's formula for the defect count you
need — `1/limit - 1 = 32.3` beats for one tolerated hole here — and size the population past it
with room (forty beats, a share of 0.025). Write the derivation beside the fixture's constants,
because the next reader will otherwise shrink it back for speed. The mirror case is the SATISFIABLE
control: to make a share-based verdict MOVE, derive the defect count the same way
(`limit x N / (1 - limit)` = 3.71 at N=120, so five clears it), never borrow an existing
failure fixture whose defect WIDTH a narrower rule declines to reach — see
[[a-guard-must-be-satisfiable-not-just-failable]] and
[[plan-assertions-need-reachable-alternatives]].
