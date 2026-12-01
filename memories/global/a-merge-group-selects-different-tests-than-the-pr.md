---
name: a-merge-group-selects-different-tests-than-the-pr
description: Where CI picks tests from a base..head pair, a merge-queue run selects a DIFFERENT set than the pull request's own checks — so all-green on the PR says nothing about the tests that decide the merge
scope: global
metadata:
  type: feedback
---

An affected-test selector takes a base and a head. For a pull request those are the PR's base and
its head; for a merge-queue entry they are the target branch and the `gh-readonly-queue` ref the
queue built. The two pairs select **different test sets**, so a pull request can be green on every
required check and be ejected by a test its own checks never ran.

Measured 2026-11-23 on one pull request, enqueued three times with all seven required checks green
on an unchanged head. The queue ejected it every time, on tests the branch did not touch: a scale
test's performance ratio in shard 1/3, then a process-lease drain test in shard 3/3, then the first
test again. Each merge-group run was otherwise green — 378 of 379 files, then 377 of 378 — and every
other job in both runs succeeded. The branch's own `test + typecheck` had never selected either file.

**Why this is worth knowing before it happens:** the failure looks like flakiness in your branch and
is not, and the natural response — enqueue again — is a re-roll that costs a full merge-group run
each time (~15–20 minutes and its billed minutes) and teaches nothing. Two different tests failing
across two runs of the SAME head is itself the evidence that no deterministic defect lives on that
head.

**How to apply:**
- Read the merge-group run's failing job and its failing ASSERTION before doing anything else, and
  prove or disprove reachability from your diff structurally: the failing test's imports, the files
  it reads at runtime, the schema it applies. A test that builds its own fixtures and imports nothing
  you changed cannot be yours, whatever the shard says — `[[a-mention-is-not-a-property]]`.
- Treat a SECOND ejection on the same assertion as a measurement rather than a flake, and fix it.
  Two clustered readings of one ratio or timeout are a population, not noise.
- Expect the bound or timeout to have been calibrated on a machine class the merge group does not
  use — `[[normalise-a-ci-measurement-against-an-in-job-control]]`.
- A commit that touches the offending test file pulls it into the pull request's OWN selection, so
  the fix gets verified on the PR's checks before the queue sees it. That is a reason to land such a
  fix where it will be exercised rather than where it looks tidiest.
- Say plainly, in whatever record you keep, that a green pull request check was never a statement
  about the ejecting file. Otherwise the next session reads the green checks as exonerating the
  branch and goes looking in the wrong place — `[[a-jobs-first-failing-step-hides-the-steps-behind-it]]`.
