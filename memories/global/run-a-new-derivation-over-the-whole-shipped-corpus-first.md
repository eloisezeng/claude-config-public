---
name: run-a-new-derivation-over-the-whole-shipped-corpus-first
description: A new derivation rule is a claim about every artifact already shipped, so run it over the WHOLE corpus and count what MOVES before wiring it into the producer — an unintended movement names the case the rule got wrong, and the usual cause is one word meaning different things by SOURCE
metadata:
  type: feedback
  scope: global
---

A new derivation rule — one that turns stored data into a value a user reads — is a claim about **every artifact already shipped**, not only about the ones that motivated it.
Before wiring it into the producer, run it over the entire existing corpus and **count, item by item, which values MOVE**.
The movements you did not intend name the case the rule got wrong, and no test written from the motivating example can see them, because the motivating example is exactly the input the rule handles correctly.

**Measured 2026-11-30** (your-extension-project, PR #149, exercise Timelines).
A rule turned the labels a workout video prints on screen into a name for each part of the workout.
Three of its clauses were obvious, and the fourth said that PULSE and HOLD are qualifiers rather than exercise names, so they name nothing.
Run over all six already-shipped Timelines before being wired in, that rule **deleted two legitimate names**: parts 9 and 15 of a different video are genuinely called "PULSES", and that name arrived from the **countdown caption**, not from a banner burned into the picture.

The shape of the defect generalises past the instance.
**One word carries different meaning by SOURCE.** The remedy is to split the rule by source rather than by word — the same string is refused as a burned-in LABEL and kept as a countdown CAPTION — with a test asserting that the two sources give *different* answers for the same input, since a test that only confirms the intended case cannot tell the split from a rule that ignores the source entirely.

The corpus run is also what licenses the final claim.
After the fix, **exactly one name moved** across all six shipped Timelines, which is the number the change intended to move, so the count is evidence rather than a hope.
Where the corpus is already a test fixture (here the suite rebuilds two shipped Timelines byte-for-byte from their committed raw reads), that run costs one command and is the cheapest reachability measurement available.

**Two rules that follow.**

1. Count the movements before wiring, and state the expected count in advance. A rule whose corpus run moves more than you predicted is not ready, and the surplus is the finding.
2. A clause phrased as "X is never a name" is a claim about every X in the corpus. Grep the corpus for X first and classify each hit, because the hits that are legitimate names are the ones the clause will silently destroy.

