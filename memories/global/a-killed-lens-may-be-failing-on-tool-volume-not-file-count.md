---
name: a-killed-lens-may-be-failing-on-tool-volume-not-file-count
description: A review lens killed on log idleness is diagnosed by comparing its log BYTES against a sibling that cleared the same window — that magnitude test, not a file count, decides whether to split the task or widen the window
metadata:
  type: feedback
---

A watchdog kills a review run on log IDLENESS, so the cause is always "it stopped writing", never a
file count. **The magnitude test against a free control decides WHICH remedy applies, and it is the
first thing to run**: measure the failing track's attempt-log BYTES and compare them with the log of
a sibling lens of the same panel that CLEARED the same window.

**Volume ABOVE the passing envelope means split the task, and widening the window buys the same run
more rope while verifying nothing extra.** Measured 2026-11-25 on one plan panel: the failing
track's three attempts reached 770,359 / 445,792 / 916,420 bytes, each one's last line inside a
large grep's streamed output, while the lens that finished logged 569,280 and the cheap one 107,108.
The failing track had already been narrowed to two full-file reads, so the file count was not the
variable — it was doing roughly twice the TOOL WORK of the lens that fitted. Split by the task's own
numbered attack items into halves whose log volume each sits inside the measured passing envelope,
give each half ONE full-file read, tell each half which items its SIBLING owns so neither spends
findings there, and tell both to narrow any grep returning more than about eighty lines. Both halves
landing on ATTEMPT 1 is the proof the split was the remedy; a half killed again means the envelope,
not the split, was wrong.

**Volume BELOW the passing envelope EXONERATES the task and names the window.** Measured 2026-11-27
on one spec panel: the failing lens's attempts logged 204,664 / 1,317,905 / 177,825 bytes while a
sibling that PASSED the same window logged 1,385,856 — more than any failing attempt — so no volume
story survives. Two further tells pointed the same way: two attempts died at the IDENTICAL output
point, the end of the lens's analysis, which is a run going silent to compose its envelope rather
than one drowning in tool output; and the task was five explicit enumerations, whose whole cost is
that final silent composition. `run-codex.sh`'s own `STALL_LIMIT` comment licenses the fix — "override
via env for runs with long silent final composition" — and the in-family value is already written
there: 15 polls (~150s) read-only against 60 (~600s) for `--write`. `RUN_CODEX_STALL_LIMIT=60`
landed the same prompt on ATTEMPT 1 in 7m07s. That buys no reduction in what is verified, because
the task is unchanged; narrowing it would have been the remedy that verified less.

**Why:** both remedies are sizing, and the only honest unit is the volume a comparable run
completed. A file-count story explains the first failure of this class and then stops explaining the
second, because a lens told to grep instead of read can stream more bytes than the reads it
replaced — and a volume story stops explaining the third, because a lens can be killed while
thinking, having written less than the sibling beside it.

**How to apply:** run the magnitude test before choosing, say in the record which side of the
envelope the failing run sat on, and name the remedy that measurement licensed. Add any split halves
to the prompt generator's track table rather than hand-writing prompts, and give that generator an
`--only <track>` filter so regenerating one track leaves its landed siblings' prompt files
byte-identical. Settle the outcome from the VERDICT FILE either way: a killed run's salvage file can
hold ZERO findings — measured, all five of its "is a finding" hits were the prompt echoed back — so
reading 46 KB of it before relaunching buys nothing, and the launcher's own `[watchdog] verdict
written on attempt N` line is what says the relaunch worked. Related:
[[a-tail-window-is-not-a-failure-report]] · [[a-task-notification-reports-the-last-commands-exit]] ·
[[preflight-the-cost-before-you-pay-for-it]] · [[codex-exec-hang-watchdog]]
