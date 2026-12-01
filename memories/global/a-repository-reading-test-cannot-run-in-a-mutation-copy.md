---
name: a-repository-reading-test-cannot-run-in-a-mutation-copy
description: a test that reads version control (a diff, a merge base, the remote) is unobservable in every copy-based mutation harness and fails for the positive control and every mutant at once, so a diff-shaped repository claim belongs in a hand-run script and never in the suite
scope: global
metadata:
  type: feedback
---

A lane-scoped claim about version control — "no file under `wire/` moved in this lane", "the remote
is the one I think it is", "this branch's diff touches nothing held" — reads naturally as a test
case, and it is the one shape a copy-based mutation harness cannot run.
Every such harness copies the TRACKED FILES into a temporary directory with no `.git` in it, so the
case fails identically armed and disarmed: it takes down the positive control and every mutant in
the same breath, which is the one failure mode that cannot be told from a kill.

**Why:** the claim is about a DIFF, and a diff is answered by git and by nothing else.
It therefore cannot be re-expressed inside the suite: a frozen digest of the held paths reddens the
moment another seat legitimately changes one of them on the default branch, and a hand-typed path
list is the restated exemption that gets widened until it reads green on what it was written to
catch.

**How to apply:** put the claim, WITH its control, in a tracked script that is not a `*.test.ts`
file — no battery copies a script, so this honours the constraint rather than evading it — and run
it as a named verification leg.
Resolve the base with `git merge-base HEAD origin/main` rather than writing an authoring-time sha,
which false-fails on somebody else's landed commit.
Expect the repository to grow a guard forbidding the shape while you work: one landed on `main`
mid-branch and reddened a merged tree on a line the diff never touched, and an inbound guard whose
reason is your own harness's baseline red is in scope to obey, never to exempt.
Measured: the two cases were exactly that baseline red, and moving them left the harness's baseline
empty for all three of its file sets — [[a-mutation-harnesss-nonzero-baseline-names-unobservable-rows]] ·
[[a-ratchet-lands-into-a-tree-that-kept-growing]] · [[never-arm-a-fault-in-an-auto-syncing-tree]].
