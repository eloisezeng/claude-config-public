---
name: wait-on-the-contended-resource-not-the-sibling
description: A brief saying "wait for sibling PR X to land" names a PROXY for the resource that actually refuses you; wait on that resource, age the sibling from its seat records, and expect the queue to gain members you were never told about
metadata:
  type: feedback
  scope: global
---

A handoff that says "wait out the sibling merges of #A and #B holding the single merge lock" names
two pull requests, but the gate is the **lock**. The pull requests were only who happened to be
holding it when the brief was written. Wait on the thing that refuses you.

**Why:** a sibling's unmerged pull request is not a gate on yours, and the set of siblings is not
closed. Measured 2026-11-18: #A landed in minutes, #B was still `state=open merged=false` after a
full hour with `origin/main` unmoved, and a **third** pull request nobody had mentioned took the lock
seconds after my lock reading came back free. Waiting for "both siblings terminal" would have waited
on a queue that gains members faster than it drains.

**How to read the lock, not its shadow.** `pgrep` is the wrong instrument: a holder pid line outlives
its process (mine still named a pid dead for an hour), and a sibling's retry loop sleeping between
attempts shows NO process while the check it started still holds the lock. Test the lock itself with
a non-blocking `flock` and release it at once:

```python
fd = os.open(lockfile, os.O_RDWR)
try:    fcntl.flock(fd, fcntl.LOCK_EX | fcntl.LOCK_NB); fcntl.flock(fd, fcntl.LOCK_UN); print("free")
except BlockingIOError: print("held")
```

**Age a sibling from its SEAT records, never from the brief.** A lineage that hands itself on is not
progress: `2c421dfd` -> `5431f1dd` ("handed PR #B merge to 74319abc; still unmerged") -> `74319abc`
("handed off to 9bca8c07; three e2e flake fixes pending") -> `9bca8c07`, whose own `detail` named a
DIFFERENT pull request. #B sat behind that other work in its own lineage's queue and was never
imminent. Read each seat's `state`/`detail` and age it from its last ASSISTANT turn.

**An OPEN pull request's `merge_commit_sha` is populated** — that is GitHub's own test-merge probe,
never evidence of a merge. Read `state`/`merged`.

**The cost argument that justified waiting still holds, but it is about YOUR expensive step.** Pay for
the full check set once. Everything cheap and local — merging the base, resolving, reviewing the
interaction, the unit legs — is worth doing while the lock is held, because only the base moving
invalidates it, and re-merging a zero-overlap sibling is minutes.

**A retry driver's TRANSIENT SET is a policy decision, so write it deliberately and narrowly.** Mine
classified only "another merge check is running" as transient and stopped on a genuinely transient
refusal: `mergeable 'UNKNOWN'`, which is GitHub computing mergeability asynchronously after a push and
literally means *not yet known*. Widen to that phrase; never widen to a DEFINITE not-mergeable answer,
which is a conflict and must stop the loop. Re-run the gate that must hold AT ACT TIME (the deploy
freeze) before **every** attempt, not once at launch.

Related: [[a-control-must-match-the-probes-shape]] (the harness reports a compound line's LAST
component's status, so read the script's own marker), [[merge-green-prs-without-asking]],
[[merging-is-restarting-production]], [[a-conflicted-pr-gets-no-ci-run]].
