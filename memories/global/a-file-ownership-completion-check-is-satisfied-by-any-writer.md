---
name: a-file-ownership-completion-check-is-satisfied-by-any-writer
description: A done-check asking "has one of this group's files moved?" is satisfied by any unrelated seat that touches the file, so it attributes nothing
scope: global
metadata:
  type: feedback
---

A fan-out's completion check built from each group's FILE-OWNERSHIP list — "has at least one of this group's files moved on `origin/main` since a base sha?" — measures that the files moved and says nothing about WHO moved them or WHY.
Every sibling seat working concurrently is a writer of those same paths, so the row goes green for a group that was never dispatched.
The failure is silent and reads as success, which is the opposite half of `[[a-landed-check-over-a-path-list-cannot-see-an-added-file]]`: that one cannot see work that happened, this one cannot see that the work did not.

Narrowing the row to a file only that group may touch is the wrong repair, because a group whose requirements are satisfiable without touching that file then has an UNSATISFIABLE check, which somebody widens by hand — `[[a-guard-must-be-satisfiable-not-just-failable]]`.

**So attribute each criterion to the group's OWN merge commit M, and drop the file list entirely.**
For each acceptance criterion `P` over code content, require `P(origin/main) == TRUE` and `P(M^1) == FALSE`.
The second half is what an unrelated seat cannot satisfy: it says the criterion became true ACROSS this group's own merge.
No path is named, so no group is forced to modify a particular file, and a group that meets its requirements another way still passes.

Keep three states apart, each read from a source the gated party does not author: DISPATCHED (the `.dispatch` record), ITS OWN PR MERGED (the host, discovered by head branch, requiring `state=MERGED`, a non-null `mergeCommit.oid`, and that commit an ancestor of `origin/main`), and REQUIREMENTS SATISFIED (the criteria above) — `[[a-gate-may-not-read-its-verdict-from-the-gated-party]]`.
A group can be in any one without the next, and conflating them is how a queue reports a group done that nobody ran.

**Why:** measured 2026-12-01 on a five-group your-extension-project wave-3 queue whose rows covered 30 files (11 / 5 / 6 / 5 / 3).
All six build slots were `working` at that moment, so G5's row was satisfiable by any of three of them through `scripts/mutate.py`, and G4's by one seat through three of its five files — while not one of the five groups had ever been dispatched.
The base-sha timing trick the rows needed was also the only reason the queue was waiting on an unrelated pull request; the attribution test dissolved that dependency and left the genuine one, which is file contention — `[[parallelize-a-ranked-backlog-by-disjoint-file-groups]]`.
