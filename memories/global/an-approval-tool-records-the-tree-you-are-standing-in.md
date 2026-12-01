---
name: an-approval-tool-records-the-tree-you-are-standing-in
description: "A tool that resolves a DEPENDENCY across checkouts still runs the SUBJECT from your cwd, so standing in the wrong tree writes that tree's output as the approved baseline — run the report-only form from each candidate tree and diff the STOPPER COUNTS before any --accept, and read an \"approve X then merge\" instruction as DECIDING the tree"
metadata: 
  node_type: memory
  scope: global
  type: feedback
  modified: 2026-11-25T00:00:00.000Z
---

A tool that records "the current result is now the approved one" has two inputs, and they resolve in
different places. Its **dependency** — an interpreter, a virtualenv, a toolchain — is often resolved
helpfully across checkouts, because a tool that died in every worktree was a bug somebody fixed. Its
**subject** is whatever `cd $ROOT/<dir> && exec … -m <module>` reaches, which is the tree the CALLER
is standing in. So the helpful half hides the load-bearing half: the command succeeds everywhere and
quietly approves a different tree's output depending on where you typed it.

That matters most at the one moment such a tool is used, which is the end of a change to the very
code whose output it approves. Standing in the main checkout approves MAIN's output as the new
baseline for a branch that changed the analyzer — recording as "approved" the behaviour the branch
exists to replace, and, where main has its own unfixed drift, approving a regression nobody decided
to approve.

**Run the report-only form from EVERY candidate tree and diff the counts before any write.** The
report is free and the write is not. A difference in how many subjects "would stop a merge" is the
whole signal, and the texts tell you which tree produced them: compare the new value against what
the change's own written disposition PREDICTS, since that document is the only thing that knows
which output is the intended one.

Measured 2026-11-25, same tool, same records, minutes apart: from the main checkout **3** recordings
would stop a merge, one with a refusal text ("48 places … 55 beats … 6.82 times the usual") matching
neither the stored baseline nor the branch's expected output, and one flipping `accepted -> refused`
with its beat count going 233 -> unmeasured and its eight-counts check `passed -> failed`. From the
branch worktree **1** would, the lone unreviewed recording, with all nine siblings UNCHANGED. The
main checkout was 25 commits stale, which is why its analyzer genuinely produced worse grids, and the
inherited instruction named it.

**An "approve X then merge" instruction DECIDES the tree rather than leaving it to preference.** The
baseline has to be the answer the rule gives once the change LANDS, so approving from any other tree
records the OLD rule and the merge then moves the same record, refusing it again as MOVED — the
approval undone by the merge it was meant to unblock. Where the order is "merge then approve" the
tree is main's by construction and the question does not arise.

**The tree choice is also the SCOPE.** A flag whose help says it writes "NEW and MOVED" members
cannot be aimed at one of them, so there is no scoping argument to fall back on: whichever tree you
stand in decides the whole set that gets re-baselined in one write. Read the report's per-member
dispositions, not just its total, and say in the report to her exactly how many baselines the write
touched (mine wrote 1 of 10).

Related: `[[an-inherited-environment-fact-is-a-stale-measurement]]` — the instruction was a
predecessor's, and nothing in it was self-checking. `[[verify-claims-against-artifacts]]` — the
report's own text, checked against the disposition file, is what settled which tree was right.
