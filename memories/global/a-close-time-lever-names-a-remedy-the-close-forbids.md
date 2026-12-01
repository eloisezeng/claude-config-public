---
name: a-close-time-lever-names-a-remedy-the-close-forbids
description: A check that fires at CLOSE time and names a remedy requiring an OPEN round can never be satisfied in the round it fired on — record every artifact into its round's stores BEFORE closing, and read such a trigger's premise rather than its label
scope: global
metadata:
  type: feedback
---

A round/phase close that both PROFILES the round and LOCKS its stores creates a shape that cannot be discharged: a lever triggered BY the close names a remedy the close has just forbidden.

Measured 2026-11-20 on one `codex-converge` arc. `loop.py close-round --track=diff-correct-r2 --round=2` printed `TRIGGERED: ['L7'] Jobs launched outside the scheduler`, and under it the exact command to fix it — `loop.py review record --track=diff-correct-r2 --round=2 …`. Running that command answered:

> cannot record a review into track diff-correct-r2 round 2: this round is already CLOSED: its profile and lever record are written … Launch into the NEXT round instead.

The advice is printed only AFTER the close, and the close is what makes it unusable. The lever can then only be dispositioned `declined`, which looks like a judgment call and is really an ordering fault one level up.

**Two rules follow.**

1. **Record every artifact into its round's own stores BEFORE closing the round** — the verdict, the range, the outcome — and treat the close as the last write, not a convenient place to notice what is missing. Where a tool prints a remedy at close time, that text is a defect in the tool's ordering; the instruction belongs at launch time.
2. **Read a close-time trigger's PREMISE, never its label.** L7's label said the job ran outside the scheduler, and the profile's own first row contradicted it: `ledger diff-correct-r2/r2/review [child rc=0]`, read from the ledger. The real fact was narrower — a second store had no row naming the verdict FILE, so the profiler could not match the artifact to the ledgered job and double-counted it (26m22s of review across a 13m11s window). A disposition that restates the label records something false; one that states the measured fact leaves the next session able to act.
   A second instance of the same class, measured 2026-11-24 on the your-project per-piece arc: `L1 Waits serialised with the fixes` triggered on two tracks (`9m14s of 17m20s` and `11m05s of 15m55s`) reporting "ONE blocking call with an idle machine behind it", and the machine was NOT idle — the spec revision, the BPM settlement and its two scripts were all authored inside those exact windows with no model-side job running.
   The profiler can only see LEDGERED jobs, so any stretch of authoring produces no timed artifact and reads as wait.
   The fix is mechanical and belongs at launch time, as rule 1 says: `loop.py note --track <stage> --round N '<what was authored>'` makes the stretch `declared` instead of idle.
   The lever is still landed rather than declined, because the remedy (dispatch every lens before the first wait, and note the authoring that overlaps it) is real; what is false is the premise that nothing was happening.

Related: `[[a-jobs-first-failing-step-hides-the-steps-behind-it]]`, `[[a-precondition-guard-cannot-gate-the-last-step]]`, `[[a-declared-gate-command-may-never-have-been-run]]`.
