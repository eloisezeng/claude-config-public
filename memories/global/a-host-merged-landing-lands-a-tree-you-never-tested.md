---
name: a-host-merged-landing-lands-a-tree-you-never-tested
description: When the host performs the merge, the landed commit is your tested head merged against a base that moved, so the gate owes a run on the landed sha
scope: global
metadata:
  type: feedback
---

A green branch lands one of two ways, and they differ in WHAT GETS TESTED.

A pinned direct push (`git push origin HEAD:main`) is atomic: it succeeds only while the base
is exactly the commit you merged in and ran the gate on, so the landed tree IS the tested tree.
It cannot win against a base that moves faster than your own gate. Measured: a base taking a
sibling's merge roughly every two minutes against a 2.5-minute full gate refused the pinned
push on the first try and would have refused every retry.

A host-performed merge — a pull request's merge button, a merge queue — always succeeds, and
that is the cost: the host merges your tested head against the base's THEN-CURRENT head, so
the commit that lands is a tree nobody has run anything on. The pull request reading
`mergeable: MERGEABLE`, `mergeStateStatus: CLEAN` and `headRefOid` equal to your tested sha
says your HEAD was reviewed; it says nothing about the merge the host is about to compute.

So when the base moves faster than the gate: stop chasing it with re-merges, land through the
project's own path (read its history — every landing being `Merge pull request #N` is the
answer), and then FAST-FORWARD your worktree to the LANDED commit and run the whole gate
there. That run, not the branch's, is the last-full-suite fact worth recording, because it is
the only one about a commit anybody will ever check out.

Bound the risk before landing rather than after: at each re-measure, intersect the files the
base's new commits touched with the files your branch changed. A zero intersection does not
prove the merge correct — git cannot see a literal one side moved and the other side anchors
on — but it is the number that says whether the untested merge is a formality or a gamble.

Related: [[merge-clean-is-not-merge-correct]] · [[a-ratchet-lands-into-a-tree-that-kept-growing]]
· [[a-merge-group-selects-different-tests-than-the-pr]] · [[a-subset-run-is-not-a-suite-run]]
· [[watch-the-run-you-triggered]]
