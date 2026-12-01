---
name: a-mutants-width-is-a-constant-the-subject-can-move
description: A control's mutant spells a width, an anchor or a count as a constant while the subject moves it, so the control goes silent or aborts and reads as the subject's defect
metadata:
  type: feedback
scope: global
---

A control proves a guard can fail by feeding it a mutant, and the mutant is almost always spelled
as a CONSTANT: strip two paths, rename this literal string, drop this member. The guard's
sensitivity, meanwhile, is DERIVED from the document — a floor's margin, a list's membership, a
heading's name. The constant and the derivation drift apart the moment anyone edits the subject,
and both failure modes accuse the wrong party.

**The silent one.** A floor `red_paths >= red_tasks` has margin `red_paths - red_tasks`. A mutant
stripping two paths crossed a margin of 1 and lands exactly ON a margin of 2 (12 >= 12 passes), so
it reports nothing — measured when one amendment gave one task a second test path. The control
reads as a guard that stopped working.

**The loud one.** A control anchored on a document literal raises at its occurs-exactly-once check
and ABORTS, so every control after it never runs while the file still prints a total for the ones
that did. Measured: an anchor absent from the plan on `origin/main` and at every commit of the
branch stopped a file at check 18 of 30, leaving 11 controls unrun — including the three the
suite's own README cites as its argument. A control file that cannot finish is fail-open reporting,
so repair the reporter before judging the subject.

**Fix: find the width with the WRITER RUN DRY.** Do not recompute the guard's arithmetic in the
control — that is a second copy of the rule. Apply the mutation one unit at a time until the guard
itself first speaks, then pin the boundary from BOTH sides (`boundary` fires, `boundary - 1` is
silent) and assert `boundary >= 2`, or the silent half is the untouched document and proves
nothing. Read every anchor from the guard's own reader (`taskguard.MUTANT_RED`) rather than
spelling it, and derive a mutant's SUBJECT from a live predicate too — the row whose listing is
load-bearing, not the row that was load-bearing when the control was written.

Settle such a red by running the SAME control files against `HEAD~1` in a pinned worktree before
acting: a control's red is indistinguishable from unfinished work until someone runs the other
side. Measured on one commit: it fixed three control failures, caused two, and inherited four.

Related: [[a-ratchet-lands-into-a-tree-that-kept-growing]], [[a-mention-is-not-a-property]],
[[a-guard-must-be-satisfiable-not-just-failable]], [[an-armed-watcher-holds-its-boot-config]].
