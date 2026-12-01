---
name: a-landed-check-over-a-path-list-cannot-see-an-added-file
description: A has-it-landed gate built on git diff over a hand-typed pathspec reads green for every file the branch ADDS outside that list
scope: global
metadata:
  type: feedback
---

A completion gate of the shape `git diff --name-only origin/main origin/<branch> -- "${PATHS[@]}"` answers only about the paths named in `PATHS`.
A file the branch **adds**, and that main never gains, differs — but only if its path is in the list, so an addition outside the list is invisible and the gate reports LANDED the moment every named path matches.
The sharpest case is the one that bites: the arc's own new deliverable is exactly the file nobody thought to add to a list written before it existed.

**So name every path the work CREATES, explicitly, with the reason in a comment beside it, and take the control:** re-run the gate and require its reported path count to GROW by the additions you just named, with the new path printed in the list.
A repair you cannot see in the check's own output is a repair of the copy you edited — `[[enumerate-the-transforms-between-authoring-and-use]]`.

**Why:** measured 2026-11-29 — a lane's `done-check.sh` listed `docs/specification.md docs/trace.md scripts extension server shared` and omitted `docs/implementation-plan.md`, the 1,400-line plan the whole arc existed to produce, so the plan could have failed to merge with part 1 green; adding it took the reported difference from 23 paths to 24.
The gate's other half was sound and both halves ran every time, which is what made the hole hard to see: a gate exiting non-zero for a true reason hides that one of its clauses cannot fire — `[[a-declared-gate-command-may-never-have-been-run]]` and `[[a-jobs-first-failing-step-hides-the-steps-behind-it]]`.
