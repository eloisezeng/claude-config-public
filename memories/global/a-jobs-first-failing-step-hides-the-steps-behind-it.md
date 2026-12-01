---
name: a-jobs-first-failing-step-hides-the-steps-behind-it
description: "anything that short-circuits at its FIRST failure describes that failure and NOTHING behind it — a CI job's later steps read `skipped` (never evaluated, not fine), a hard assertion inside a walk leaves no trace at all, and a row's later assertions leave none either — so list the step conclusions, make a per-member assertion SOFT, re-measure EVERY reading a short-circuited row asserts (coupled pins half-repaired redden a sibling row), and never let a regeneration be decided from a report that stopped early"
metadata:
  node_type: memory
  scope: global
  type: feedback
---

A job that fails at step 3 of 6 tells you about step 3 and about nothing after it.
Steps 4 to 6 come back `skipped`, which looks like "not applicable" and means "never evaluated".
A red that is correctly diagnosed is therefore still only PARTIALLY diagnosed, and the half you
cannot see is the half that surprises you after you fix the first one.

**Why:** the failure report is shaped by short-circuiting, not by the number of problems. The
stronger the first gate, the longer a second gate can sit unevaluated behind it — and the first
gate lifting is exactly the moment the second one fires, which is the worst moment to meet it.
Measured: a pull request opened eight minutes after a deploy freeze was armed, where the freeze
check is step 3 of the `scope` job and two REQUIRED declaration gates are steps 5 and 6. Every run
the branch ever had died at step 3, so a predecessor session wrote "the red checks are the freeze,
and nothing else — do not go looking for a defect", which was true of every observation available
and false about the branch. The freeze lifted, the re-run passed step 3, and step 5 failed
immediately on a declaration that had never once been checked.

A SEQUENCE OF ASSERTIONS inside one test function is the same defect at the smallest scale, and it
is the one shape an inherited instruction routinely undercounts. Measured: a row asserting seven
pinned readings failed on the first, and the brief handing the repair forward named TWO numbers to
measure — so even the instruction written to defeat the short-circuit was short by four. Measuring
all seven in one process over one read of the subject's data found FOUR had moved, not one.
Repairing only the number a traceback names is worse than incomplete when the pins are COUPLED: a
sibling pin fed a derived `moves` property, so writing one of the pair would have flipped it and
reddened a DIFFERENT row about a ninth member, which reads as a new defect in another subject
rather than as half a repair.

A hard assertion INSIDE a loop over a population is the same defect with no `skipped` marker to
warn you. Measured: a Playwright manifest walk compares one committed picture per screen with
`expect(page).toHaveScreenshot(...)`, which throws, and `landing` is the first row of the manifest.
A run reporting `landing-host.png` as its single failure was hiding seven more moved pictures that
were never compared at all, and the report read "1 failed" — complete, and wrong. The predecessor
regenerated the one picture the report named, which RESTORED the seven stale ones, and the branch
read green to everybody including its own author.

**How to apply:**
- Read the job's STEP CONCLUSIONS, not only the failing line:
  `gh api repos/O/R/actions/jobs/<id> --jq '[.steps[]|{n:.name,c:.conclusion}]'`. Say out loud
  which steps are `skipped`, and treat each as an unmeasured gate.
- Never write "the red is X and nothing else" while any later step of that job is `skipped`. The
  honest sentence is "the red is X; steps N..M behind it have not been evaluated".
- A per-member assertion inside a walk is SOFT (`expect.soft`), so one run names every member that
  moved. A hard one turns a population check into a check of its first member.
- Re-measure EVERY reading a short-circuited row asserts, from the row's own source, before writing
  any of them — and ask which of them feed a DERIVED value, because a half-repair of coupled pins
  reddens a sibling row and accuses a subject that did nothing.
- Never decide a REGENERATION — of a baseline, a golden file, a fixture — from a report that
  short-circuited. Regenerating what such a report names restores everything it never reached, and
  the restored staleness is invisible in the diff.
- When the blocking condition is someone else's and will lift on its own, expect the queue behind
  it and budget for it — the fix for the first gate buys you the right to meet the second.
- A gate you have never seen run is worth evaluating EARLY, by hand, under the consumer's own
  condition (its real env vars, from its real cwd), rather than discovered at merge time.
- A validator that accepts a cheap escape (`none`, an empty value) accepts a FALSE one just as
  readily. Answer what is true and measure the answer — `[[verify-claims-against-artifacts]]`.

Related: `[[a-new-first-guard-retires-the-old-ones-coverage]]` is the same ordering property inside
a test suite rather than in a failure report, and `[[a-tail-window-is-not-a-failure-report]]` is
the case where the reporter itself loses the line that names the cause.
