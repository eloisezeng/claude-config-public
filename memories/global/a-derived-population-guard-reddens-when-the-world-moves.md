---
name: a-derived-population-guard-reddens-when-the-world-moves
description: A guard that derives its population at act time changes verdict when the world moves, not when your diff does — so run it before your first edit, and read WHICH half fired, because the two halves' remedies are opposite
metadata:
  type: feedback
scope: global
---

A guard that DERIVES the set it quantifies over at act time — remote branches, a directory scan,
`git ls-files`, a live query — answers about the WORLD and not only about your diff.
Its verdict therefore moves while you work, and the red you meet on your first run may belong to a
sibling landing rather than to anything you typed.

**Run such a guard BEFORE your first edit.**
That one reading is what separates "my change did this" from "the world moved", and without it you
spend the expensive half of the debugging on the wrong subject — your own diff, which is the thing
you can see and so the thing you will blame.

**Read WHICH half fired, because a two-sided derived-set assertion has OPPOSITE remedies.**
A declared carve-out leaves the live set for two different reasons: your branch no longer changes
that file (the entry outlived its change, or the change is not committed yet), or your branch still
changes it and nobody else does (the sibling LANDED, and the carve-out now silently exempts the next
real overlap). The first asks you to make the change or drop the entry; the second asks you to
DELETE the exemption. Fixing the half that did not fire leaves the defect and reads green.

**A guard reading the COMMITTED diff cannot see your untracked files**, so its answer about your own
side changes at commit time rather than at edit time — expect the set to grow by exactly your new
files on the next run, and check that none of them needs declaring (declaring an uncontested one
re-trips the stale half, which is the behaviour that keeps the list honest).

Measured 2026-11-23 in the your-project repo: an analyzer stage-boundary guard's stale half fired right
after a fix's edits, and the cause was `origin/main` moving 23 commits forward — one of which merged
the very branch the carve-out named — after the seat's objective had been written and verified as
"unmoved". The 26 changed analyzer files were identical either way, and the repair was deleting one
entry rather than adding one. Related: [[a-ci-red-may-be-a-sibling-fix-already-on-main]],
[[a-ratchet-lands-into-a-tree-that-kept-growing]], [[a-state-guard-is-a-snapshot-not-a-latch]],
[[a-guard-must-be-satisfiable-not-just-failable]].
