---
name: a-premise-measured-on-the-old-mechanism-can-be-its-own-artifact
description: A reading taken against the implementation you are about to delete can be produced BY that implementation, so the measurement that licensed the replacement dies with it
scope: global
metadata:
  type: feedback
---

Before replacing a mechanism, a careful decision measures the one risk the replacement carries, and it takes that measurement on the code that is still running.
That reading can be an artifact of the very thing being deleted: the old implementation's own side effect — a synchronous write, a forced layout flush, an extra round trip — is what produced the observable, and the new implementation has no such side effect, so the reading is void the moment the deletion lands.
Nothing in the decision document says so, because at measurement time both mechanisms were present and only one was being examined.

**Why:** the measurement is the thing that licensed the choice, so it is load-bearing for the decision and invisible in the diff that invalidates it.
A review round cannot catch this either: the lens reasons over the document, where the reading is stated as a property of the browser, the database or the platform rather than as a property of a run.

**How to apply:** when a decision rests on a measurement taken against the OLD mechanism, re-take it against the NEW one as the first act after implementing, BEFORE spending a round on anything else, and treat a failure there as data about the premise rather than as a defect in the work.
Ask what the old code did at the instant of the reading — not what it computed, but what it TOUCHED — and expect the answer to be a side effect nobody listed.
Then settle whether the disagreement is a property or a RATE by alternating arms, because one red and one green is one sample a side (`[[an-intermittent-failure-is-a-rate-not-an-environment]]`), and where the gap turns out to be a few milliseconds wide, fix the INSTRUMENT with a budget two orders of magnitude above the measured spread and arm the mutant that never catches up, so the budget discriminates rather than tolerates.
Record the correction in the decision's own lane, since the lane is what the next session reads and it still states the old premise.

Measured 2026-11-30 on the your-extension-project exercise timer: a decision to replace a `pointermove` listener with one CSS `:hover` rule rested on a reading that the browser drops the hover when the strip moves under a still pointer.
The listener's `applyLift` had called a repaint that read a live rectangle, which flushed layout synchronously; with the listener deleted, nothing touched the page when the strip moved, and the first real-Chrome run failed on exactly that row.
Four further runs, alternating two arms, measured the hover gone at +0, +1, +1 and +2 ms, so the premise was true as a property and false as an instant, and the repair was a 250 ms budget in the scenario plus a third mutant taking `:hover` out of the selector.

Related: `[[a-chosen-options-premise-may-be-false]]`, `[[a-positive-control-goes-vacuous-when-the-subject-adopts-its-state]]`, `[[an-inherited-environment-fact-is-a-stale-measurement]]`.
