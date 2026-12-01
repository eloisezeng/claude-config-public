---
name: a-decisions-only-record-may-be-an-e2e-file
description: A mechanism that looks like a defect may be a deliberate migration whose only record is an e2e file, invisible to the unit suite and to every review lens
metadata:
  type: feedback
scope: global
---

A review panel reads the code and the unit tests.
A deliberate decision can live in NEITHER: its only record is a comment in an end-to-end spec, where no lens looks and no unit test fails.
So a mechanism that reads as an obvious defect — a value invented from the current state, a write that looks redundant — can be the thing a documented migration exists to do, and removing it reddens only the e2e step.

**Before removing a mechanism, grep the e2e specs for it and read their HEADERS**, not just the assertions: the sentence that records the decision is usually a comment above the fixture, phrased as a requirement ("the migration must backfill + persist its anchor on load").
Two tests pinning the two consequences of one mechanism is the signature of a decision, not of coverage.

A reviewer's finding and that decision can BOTH be true, about different moments — inside one release's numbering versus across a renumbering — and the term that keeps both is usually an ERA STAMP the sibling feature already has.
Measured: `remapLabels` backfilling a legacy label's seconds was a real defect across a block renumbering, moving one label 73.08 s from its own music; removing it moved another label 274 px against a 2 px tolerance and broke the documented migration.
A Codex lens reading only the code reached the same verdict as the e2e failure, from the caller contract, so the tell was reachable — but not from the diff alone.

When the keeping-both term is a design the current job did not scope, REVERT to byte-identical with the reviewed sha and file the finding, rather than shipping either half.

