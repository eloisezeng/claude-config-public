---
name: a-review-launched-before-the-round-closes-refuses-in-the-same-second
description: "The round gate refuses a review LAUNCHED before the previous round is closed, and the refusal prints the launcher's own COMPLETE line with no verdict — so read ELAPSED TIME and whether the run log was ever CREATED, never the verdict's absence, and close round N before launching N+1"
metadata:
  node_type: memory
  type: feedback
  scope: global
---

`loop.py run --kind review` calls `loop.py gate`, which refuses while the PREVIOUS round is unclosed or holds an undispositioned triggered lever.
The refusal happens at LAUNCH, so a review launched while fixing the round it reviews never starts — and the wrapper around it keeps going.

**Measured 2026-11-26** on the your-university-scheduler slice-1 arc.
I committed four fixes, snapshotted the head, launched the round-4 lens, and only THEN closed round 3.
The launcher log read `=== slice1-micro-review-r4 starting 07:50:32Z ===` and `=== slice1-micro-review-r4 exited rc=6 07:50:32Z ===` — **the same second** — then `NO VERDICT`, then its own unconditional last line, `SLICE1 MICRO-REVIEW R4 COMPLETE`.
The cause existed in exactly one place, the `.launcher.log`: `loop.py: GATE REFUSED launching review for track slice1-review round 4: round 3 of track slice1-review is not closed`.
After `close-round` plus `lever --state landed`, `loop.py gate` printed `GATE PASS: round 3 closed at 11-26 23:51:45; triggered ['L1'] all dispositioned`, and the relaunch had a 1,507,291-byte `run.log` within a minute.

**The absent verdict does not discriminate.** "The gate refused and nothing ran" and "the lens ran and wrote nothing" both leave no verdict file, and the wrapper says COMPLETE for both.
The two tells that DO discriminate are cheap: the **elapsed time** between the launcher's own start and exit lines, and whether the **run log was ever created at all** — a refused launch leaves no run log, where a lens that ran and found nothing leaves a large one.
Read the `rc=` too: `rc=6` is the gate, not the model.

**The ordering rule:** close round N — `close-round`, then `lever --state landed|declined` for every TRIGGERED lever — BEFORE launching round N+1's review.
That is also the order the gate exists to enforce, so obeying it costs nothing: the one thing it buys is that the launch does not silently become a no-op at the exact moment the round looks finished.
Where the launcher is detached with `nohup`, expect `run-codex: one-lens-per-job guard ABSTAINED -- no job shell in this process's ancestry` as well; that abstention disables a guard rather than refusing a run, and it is the right trade when the review must outlive the seat that launched it.

Related: [[a-quarantined-verdict-closes-its-round-vacuously]] is the same blindness at CLOSE time rather than at launch time, and [[a-write-run-may-answer-with-a-design-and-stop]] is the third member of the class — a run that exits 0 having written nothing.
