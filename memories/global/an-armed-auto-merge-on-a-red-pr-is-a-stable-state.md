---
name: an-armed-auto-merge-on-a-red-pr-is-a-stable-state
description: "An inherited \"enqueued for auto-merge\" is not a prediction that it will merge — auto-merge armed on a failing pull request is a STABLE state that never resolves, and it reads as progress in every brief and every listing"
metadata:
  node_type: memory
  type: feedback
  scope: global
---

`gh pr merge <n> --auto` arms a trigger; it does not queue a merge. On a pull request whose required
checks are red, the armed trigger simply never fires. Nothing retries, nothing times out, nothing
pages: the pull request sits open with auto-merge enabled for ever, and **every surface describes
that as in-flight.** A predecessor's handoff says "enqueued for auto-merge", `gh pr view` says
`auto_merge: enabled_by: …`, and the lane ledger says open. None of them is lying and none of them
is a prediction.

**Why:** the costly half is that waiting is the wrong action and is indistinguishable from the right
one. A successor that inherits "enqueued" and does the correct, patient thing — get on with the next
stage and let the queue land it — burns its whole window against a pull request that was never going
to merge. The failure has no clock, so it does not surface as a stall; it surfaces weeks later as
"why is this branch still open?".

Measured 2026-11-25 on your-other-project #662: the brief said enqueued for auto-merge and it was,
with `mergeable: true`. It was also failing. `scope` had failed at step 3, "Require the Repairs
declaration", in 10 s, which turned the required context `test + typecheck` red through the shard
rollup — and the step BEHIND it, "Require the Convergence declaration", read `skipped`, which is
NEVER EVALUATED and was missing its line too. Both lines were absent from the body. Repaired, the
same commit went green and merged in six minutes.

**How to apply.** On inheriting any claim that a pull request is enqueued, queued, in flight or
awaiting merge, read the CHECKS at its head sha before planning around it, and read them as step
conclusions rather than check names (`[[a-jobs-first-failing-step-hides-the-steps-behind-it]]`): a
job that failed early hides every gate behind it, and the first gate lifting is exactly when the
second fires. Treat `mergeable_state: blocked` with auto-merge armed as a BLOCKED pull request, not
a waiting one. Where the red is a body-parsed gate, the repair is not a re-run
(`[[a-body-parsed-ci-gate-is-re-read-only-by-a-new-push]]`): close-and-reopen re-fires the event with
the current body, adds no commit, and keeps HEAD on the reviewed sha, which an extra commit would
not. Verify the body against each parser locally AND against the body the host actually STORES, read
through GraphQL rather than REST (`[[gh-axi-rest-truncates-long-fields]]`). Then re-arm auto-merge,
because closing the pull request disarms it. Pairs with
`[[an-inherited-environment-fact-is-a-stale-measurement]]` — an inherited merge state is a
measurement with a timestamp, and this one has no self-correcting half at all.
