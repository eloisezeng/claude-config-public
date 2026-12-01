---
name: a-git-checkout-restore-discards-the-change-under-test
description: Restoring a mutant with `git checkout -- <file>` reverts to HEAD, so in a tree with uncommitted work it deletes the very edit the battery was verifying
scope: global
metadata:
  type: feedback
---

`git checkout -- <file>` is not a restore, it is a reset to HEAD — so a mutation battery that arms
in place and restores that way DELETES the uncommitted change it exists to verify, and it does so
one file at a time while the tree still looks plausible.

Measured 2026-11-23: a six-mutant battery over five production files reverted every one of them to
HEAD. The test-file edits of the same task were untouched, because no mutant had been armed in them,
so `git status` still showed sixteen modified files and the suite still collected. The tell was the
NEXT mutant failing to arm with `0 occurrences` of an anchor the file had held a minute earlier, and
a restore assertion comparing the tree before and after printing DIFFERENT.

**Why:** a mutant's restore is a claim about BYTES, and `git` can only restore the bytes it has. An
uncommitted change is in neither the index nor HEAD, so there is nothing for `checkout` to put back.
The failure is silent in the only direction that matters: the armed file is replaced by something
that compiles and passes, since HEAD was green.

**How to apply:** copy the file's bytes to a scratch directory BEFORE arming, restore from that
copy, and re-assert its sha256 afterwards in the same script — a battery that cannot prove it
restored has not restored. Commit first where you can, which makes `checkout` correct again, and
prefer parameterising the tool under test by PATH and mutating a copy — see
[[never-arm-a-fault-in-an-auto-syncing-tree]]. Read a `MISARMED` / `0 occurrences` report as a claim
about the TREE, not about the anchor string: the anchor was usually right and the file moved under
it. Related: [[a-mutant-must-arm-where-the-consumer-reads]],
[[verification-claims-are-earned-per-item]].
