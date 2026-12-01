---
name: a-gate-step-red-on-the-base-trains-every-seat-to-attribute-past-it
description: a required gate step that fails on the BASE makes every landing's correct attribution a rehearsal for waving through a real regression, so file the base failure as its own work the first time and say how many landings have passed it
metadata:
  type: feedback
scope: global
---

A landing gate step that is red on the BASE as well as on the branch gets attributed away, and
**each attribution is individually correct**: the branch did not cause it, so the landing proceeds.
The danger is the HABIT, not the reasoning. By the third landing the step's red is expected, and a
seat that has learned to expect it will attribute past a failure that genuinely IS the branch's,
because the first move is now "check whether main has it too" rather than "read what failed".

Measured on the your-extension-project `g-fanout-*` arc (2026-11-29/30): `landing-gate.sh` step 04 `ext-e2e` was red
for all **three** cluster landings, four reproducible failures in one mockup spec hanging 30s on a
`window.ExtFonts` signal, and all three seats attributed it away. Nobody repaired it and nobody
counted that it had happened before, so the count itself — the fact that makes it a design problem
rather than a nuisance — existed in no artifact until the last landing.

**Do three things the FIRST time a gate step is red on the base.**

1. ATTRIBUTE it properly anyway: alternate the sides, two samples each, rebuilding per side, and
   compare the failing NAMES rather than the counts — identical sets are the proof, and a count
   can match for different reasons. One sample a side cannot separate "pre-existing" from "flaky".
2. FILE the base failure as its own startable work, with the logs' paths, the failing names, and
   the one question a repair must answer first (here: has it ever passed on the base, or did a
   recent merge break it? — those are different lanes with different repairs). A note inside a
   handoff file is not startable; a lane is.
3. ASK IN THAT FILING whether the step belongs in the required gate while it cannot pass on the
   base. A step that is always red teaches the gate's readers to skip it, which is strictly worse
   than not running it, because it still costs the minutes and still reads as coverage.

Do NOT repair the base failure inside the landing that found it: that widens a diff whose purpose is
to carry somebody else's work, and it mixes two changes whose reviews are unrelated. Land, then file.
