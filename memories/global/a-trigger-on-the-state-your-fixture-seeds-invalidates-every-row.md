---
name: a-trigger-on-the-state-your-fixture-seeds-invalidates-every-row
description: "a sibling branch's DB trigger on the terminal state your fixture seeds directly stamps every seeded row, so the reds land on PRECONDITIONS and read as dozens of broken tests rather than one changed fact — rebuild the seeder in the LEGACY shape through a write the trigger does not watch, pin the new regime in its own cases, and read your repair's own red as the finding"
metadata:
  node_type: memory
  scope: global
  type: feedback
---

A fixture that seeds a terminal state DIRECTLY is invalidated the moment anyone adds a trigger on
that state. Every row the seeder builds silently gains the new stamp, so the failures arrive at the
rows' PRECONDITIONS rather than at their subjects, and a batch of dozens reads as "the tests pin the
old world" when the real content is one changed fact.

**Why:** a seeder writes the end state because that is cheap; a trigger watches the transition into
that end state. Insert a row already in the state and the trigger fires on the INSERT, so there is
no "before" the fixture can occupy. Measured 2026-11-25: a sibling slice's
`AFTER INSERT ... WHEN NEW.status = 'passed' AND NEW.workflow_state = 'CLOSED'` trigger stamped
`closed_at = datetime('now')` on every row a closed-name fixture seeded, and 42 table-driven rows
failed on their own `expect(...).toEqual({kind: 'eligible'})` baseline — the assertion that made each
row's keep reason the ADDED evidence's own — because a stamp dated today put every row inside the
30-day line. Nothing was wrong with the product or with the 42 subjects.

**How to apply:**
- Read the trigger's `WHEN` and its `OF <columns>` list before touching a single expectation. All
  three triggers there were `AFTER INSERT` or `AFTER UPDATE OF status, workflow_state`, so an
  `UPDATE` naming ONLY the stamped column is invisible to every one of them. That is the write that
  rebuilds the legacy shape, and it is not a loophole: it is exactly the state of the rows that were
  already in the state before the triggers shipped, which is what any back-fill exists to serve. One
  line in the seeder turned 56 reds green with no assertion weakened.
- Give that clear a POSITIVE CONTROL in its own case — the stamp present, then absent, with the two
  other columns unchanged — or "the seeder clears it" is a comment rather than a measurement, and a
  later trigger on the cleared column restores the stamp while the suite stays green.
- PIN the new regime in its own cases rather than only stripping it away: the trigger stamps on
  insert, it stamps when a live row transitions in, and the state the old reason named is now
  reachable only from the legacy shape. Carry NO early return into those cases — a row that returns
  before asserting is green while running nothing, which a summary cannot show — so assert the
  regime premise once instead.
- **Read your own repair's red as the finding.** Repairing by hand, I asserted the pre-trigger route
  on the one case that genuinely produced it, and that case went red: the writer writes its receipt
  and its status in the SAME transaction, so the same statement fires the trigger and the new route
  outranks the old. That is how I learned the old route is unreachable through EVERY writer and its
  only live subject is the legacy population. The red was worth more than the repair.
- Where a verdict now reads the same either way, move each row's assertion onto the DISCRIMINATOR
  the trigger did not take over — here the witness ROUTE, through a helper written for it. A row
  whose whole claim was "this is not a witness" proves nothing once something else witnesses it.
- Fix the file's own stale prose in the same change. That header said the seven writers' rows were
  "refused — for ever, at any clock" and named the sibling's column as what would end it. It had.
  A sentence that predicted its own expiry still has to be rewritten when the expiry arrives.

Related: [[a-new-first-guard-retires-the-old-ones-coverage]] ·
[[a-fix-that-aligns-a-grid-retires-its-tests-discriminating-power]] ·
[[a-mutant-whose-effect-is-a-skip-survives-every-row]] ·
[[a-clean-merges-defect-hides-in-the-other-sides-new-file]] ·
[[merge-clean-is-not-merge-correct]]
