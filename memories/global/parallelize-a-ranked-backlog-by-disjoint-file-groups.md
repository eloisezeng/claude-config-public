---
name: parallelize-a-ranked-backlog-by-disjoint-file-groups
description: A ranked backlog's order is priority, not dependency; fan out one seat per disjoint file group and let the merge gate be the only queue
metadata:
  type: feedback
scope: global
---

A ranked list of backlog items reads as a sequence, and running it as one is the default
mistake. The rank states priority; it almost never states a dependency. The questions that
decide the real shape are three, and none of them is the rank.

**Which items share a file.** Two items citing the same file belong in ONE seat, worked in
order, because they will otherwise conflict. Everything else can go wide. Read the item list's
own cited paths before grouping: measured on the your-project top-10 arc, items 6 and 8 both cited
`StagePlayer.tsx` while 4, 7 and 10 cited three different files, so six items collapsed to
four independent groups, not six and not one.

A cited-file list cannot tell a READER from a WRITER, so a transitive grouping over one
OVER-REPORTS the coupling and collapses the backlog back into a blob — the shape that argues
for running it serially, which is the mistake this rule exists to stop. Measured on your-extension-project's
60-task G1-to-G7 plan: 20 files were cited by two or more tasks and a union-find over them put
22 of the 60 in ONE component, while the files cited by two or more GROUPS came to exactly
eight, each already carrying a named owning group in the plan, with non-owners importing what
the owner exports. The eight edges were the real graph and the 22-task blob was an artifact of
reads. So before believing a derived coupling graph, look for a declared OWNER rule and check
the graph against it; if the plan has none, write one, because the ownership is the thing that
makes the split safe and the file list alone never states it. A seat that writes a file its
group does not own re-creates the blob in one commit.

**What the test runner contends on.** Parallel suites are possible only where each tree gets
its own ports and database. In the your-project repo each worktree needs a distinct `PW_PORT_BASE`
(a multiple of 400 above 3000); without that, concurrent suites collide and the reds look
like product defects.

**Where the real serialization is.** It is usually the MERGE, not the build. `scripts/merge.sh`
there runs the whole check set in one scratch checkout holding the port block 3800-4100, about
twelve minutes, so exactly one gate runs at a time. That constrains each item's LAST step and
nothing before it. The right shape is therefore N seats building concurrently, each waiting on
the gate's lock rather than on a sibling's pull request — never one seat waiting out a merge
before it starts the next item's work.

Do NOT pick the width silently: fan-out multiplies the burn rate, and the standing rule is to
state the tier and the width before spending it — see [[no-extra-cash-without-permission]] and
[[check-the-cadence-not-only-the-action]], which is the same question asked about rate rather
than width. Decide this at the FIRST item, since the saving is only collectable forward.

Related: [[dispatching-parallel-agents]] for the mechanics, [[isolate-agents-that-mutate-the-tree]]
for why each group needs its own worktree, [[merge-green-prs-without-asking]] for the gate.
