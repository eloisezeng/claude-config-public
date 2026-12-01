---
name: closing-a-lane-can-retire-an-open-decision
description: A lane you close on a merged pull request can be the ONLY place an undecided question is written down, so the close silently takes that question out of the open set — census a lane's HELD rows before closing it, and never trust a brief's claim that each decision "has its own lane"
metadata:
  type: feedback
scope: global
---

A lane closes because the pull request it waited on landed. That is a fact about the CODE. It is not
a fact about every row in the lane's disposition table, and such a table routinely carries one row
marked HELD, NEEDS A DECISION or WAITING — a question whose answer only the human can give. The
close is correct for the code and WRONG for that row: the lane leaves the open set, the startup
listing stops showing it, and the question is now written down only inside a file every reader
treats as finished.

The shape is nasty because nothing fails. The done-check passes, the ledger reconciles, the merge
witness confirms, and the loss is invisible in every count — a closed lane with an undecided
question inside it reads exactly like a closed lane.

**Before writing a closed status, census what the lane CARRIES, not just what it waited on.** Grep
its own body for the decision vocabulary (`HELD`, `needs a decision`, `waiting on`, `open question`),
and for each hit ask whether any OTHER lane names that question as its subject. Measure that
properly: walk every lane file, take its `status:` through `lane_status_is_closed` — the one reader —
and search only the OPEN ones. A passing mention inside an arc ledger's description of something
else is not a lane for the question; a lane whose `objective:` is the question is.

**Where nothing owns it, write the question its own lane BEFORE the close**, in final form: the
measured fact, what it costs the user, why the obvious cheap fix is wrong, the options with their
costs, and a recommendation. Then say in the closing prose which row did NOT close with the lane and
where it went, so the two records agree.

**A brief's claim that the waiting decisions are "in final form in their own lane files" is an
inherited measurement, not a fact** — re-run it. Mine was true for two of three.

Measured 2026-11-28, your-university scheduler leg 8: two lanes closing on PR #127 shared one disposition
table whose last row was the catalog's "may not be taken pass/fail" clause. No open lane named it;
the arc ledger mentioned it once inside a description of an EAS row. Re-measuring for the new lane
also sharpened the finding the brief had carried — all four ids in `REQUIRES_GRADES` are HSS and
writing requirements, so the number of MAJOR requirements whose pass/fail rule the planner enforces
is zero, not "four are covered", and the one-line fix is unavailable because that id is shared by 7
of 27 majors while only one major's page carries the sentence.

Related: [[a-precondition-guard-cannot-gate-the-last-step]], [[ops-lane-ledger]],
[[an-inherited-environment-fact-is-a-stale-measurement]], [[ask-each-question-once-in-final-form]].
