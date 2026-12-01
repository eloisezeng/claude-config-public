---
name: a-timeout-fired-in-one-shard-names-a-margin-census
description: A test that times out in a merge group but passed on the pull request lost a shard-composition lottery, not a correctness argument — census every sibling in that file sharing the expensive fixture shape, read each one's IDLE cost, and give them all a per-test BUDGET far above the measurement, proving it armed with a 1 ms control
metadata:
  type: feedback
  scope: global
---

A per-test timeout that fires in a merge group and not on the pull request is reporting the shard it landed in, and the costly mistake is to treat the named test as the subject.

Measured 2026-11-25, pull request 659 of `your-other-project`.
The merge queue ejected the pull request on `src/core/dataVolumeChecks.test.ts > A5 > keeps the blind rule answerable when a full window of worker_delay buries the failures`, with "Test timed out in 30000ms".
The same head had gone green on the pull request minutes earlier, because a merge group selects a different test set and therefore a different shard composition — `[[a-merge-group-selects-different-tests-than-the-pr]]`.

**First prove the branch's innocence by measurement, not by assertion.**
`git diff --stat origin/main HEAD -- src/core/dataVolumeChecks.ts` was empty, and the branch's only edit to the test file was in a *different* `it`.
Both halves matter: a test file appearing in your diff is not the same as the failing test appearing in it.

**Then census the file rather than the instance.**
`--reporter=verbose` prints a per-test duration, so the idle cost of every sibling is one run away.
Five rows in that file each seeded `DATA_VOLUME_CHECK_RETENTION_ROWS` = 21,600 rows one at a time, at **5.3-5.8 s each**, so every one of them sat at roughly a **5x margin** under the 30 s floor.
The runner that failed showed what eats that margin: a sibling file in the same shard, `test/guards/meta/cmMeta.test.ts`, took **236 s**.
The test that failed is the one that lost the lottery, and fixing it alone leaves four loaded chambers — `[[fix-the-class-not-the-reported-instance]]`.

**The remedy is a BUDGET, and a budget is not an assertion.**
Every assertion in those five is a row count or a verdict, never a duration, so their wall time is a property of the machine — `[[wall-clock-ceilings-measure-the-machine]]`.
Set the per-test timeout far above the measurement (26x there, not 2x): a ceiling close to the measured cost re-creates the flake, and nothing here is trying to catch a slowdown.
A real performance claim is a separate test asserting a RATIO against a calibration phase in the same process.
Check the project's own config comment first — this one already said "Tests that genuinely need to bound their own runtime state their own timeout; this is only the floor beneath them", so the convention and its reasoning were already written down.

**Prove the budget armed, because a per-test timeout is a third argument that is silently inert if it lands on the wrong form.**
Set the shared constant to 1 ms on a saved copy, confirm that *exactly* the intended tests fail with "Test timed out in 1ms", restore, and check the restore by hash rather than by `git checkout` — `[[a-git-checkout-restore-discards-the-change-under-test]]`, `[[never-arm-a-fault-in-an-auto-syncing-tree]]`.
Five failures there, and five is also the census count, which is the pair of numbers that says the fix reached the class.

Never re-enqueue and hope: that is re-rolling until green, and it leaves the next session the same ejection with no artifact — `[[an-intermittent-failure-is-a-rate-not-an-environment]]`.

Related: `[[a-load-flake-names-the-regime-it-was-measured-in]]`, `[[the-effective-timeout-is-the-min-of-two-budgets]]`, `[[changing-the-worker-count-moves-every-wall-clock-ceiling]]`, `[[a-subset-run-is-not-a-suite-run]]`.
