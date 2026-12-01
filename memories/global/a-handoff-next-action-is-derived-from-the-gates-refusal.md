---
name: a-handoff-next-action-is-derived-from-the-gates-refusal
description: a seat's next-action block written from the task list omits the step only the done check names, so three successive handoffs can each be complete about the work and silent about what makes it done
metadata:
  type: feedback
scope: global
---

A handoff's "NEXT ACTION" block written from the TASK LIST describes the work and not the definition of done, so it can omit a required step for as long as the lane runs — and every seat reads the omission as the whole picture.
Derive the block from the DONE CHECK'S OWN REFUSAL instead: run it the turn you inherit it, read what its message says is missing, and make that the last numbered step.

Measured (your-extension-project G-group fan-out, 2026-11-29): the seat done check asks whether every commit of `origin/<seat-branch>` is reachable from `origin/<integration-branch>`, so it is satisfied only by `git push origin HEAD:refs/heads/<integration-branch>`.
Three successive NEXT ACTION blocks each ended at "merge the integration branch INTO your branch and re-run the gate", which is the half that makes the merge CORRECT and not the half that makes it LANDED.
The check printed `FAIL: 7 commit(s) of origin/g-fanout-g5-g6 are NOT in origin/worktree-direction-implementation` on every turn it was run, naming the missing step in its own words, and the common brief carried it as step 2 of a section no next-action block quoted.

**Why:** a next-action block is written by the seat that just did the work, whose attention is on the task it finished; the done check is written by whoever defined the objective, and only it quantifies over "is this lane finished".
The two drift in one direction, because omitting a step costs the writing seat nothing and the reading seat everything.

**How to apply:**
- Run the declared `done-check:` the turn you inherit it and paste its exit code and message into the file — `[[a-declared-gate-command-may-never-have-been-run]]`.
- Write the next-action block's LAST step as the thing the check's refusal names, in the check's own words, and say plainly that it is the step the check reads.
- Re-read the common brief's own integration section before writing the block; a step that lives only there is a step every per-seat block can omit.
- A transition in the check's exit code is itself a measurement: this lane's 2-to-1 move proved the first push landed, and only the 1-to-0 move proves the integration did.
- The check's claim is NECESSARY AND NOT SUFFICIENT where it reads commit reachability, which is blind to a landing by rebase, cherry-pick or squash — `[[a-completion-gate-on-commit-ancestry-cannot-see-a-rebased-landing]]`.
