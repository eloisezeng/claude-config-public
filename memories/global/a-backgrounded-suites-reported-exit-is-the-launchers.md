---
name: a-backgrounded-suites-reported-exit-is-the-launchers
description: A suite launched with & from a tool call reports the launching shell's exit, not the suite's, and the killed run's log has no verdict line for any failure grep to find
metadata:
  type: feedback
scope: global
---

A long check launched with `&` from a Bash tool call is reported to you as **exit 0 the moment the launching shell returns**, and that exit says nothing about the subject.
Worse, the subject is usually *killed* when that shell goes away, so the half that had not run yet never runs.

Measured 2026-11-28 on your-extension-project's `npm run check`.
I wrote `(npm run check >log 2>&1; echo "CHECK_EXIT=$?" >>log) &` and the harness reported "completed (exit code 0)".
The unit half had finished — 739 rows, 0 failures, all in the log.
The log then stopped at `Running 117 tests using 2 workers` and ended: no Playwright verdict line, and no `CHECK_EXIT=` line at all, because the `echo` never ran either.
Re-run in the foreground, the same tree took 1.1 minutes for the browser half and printed `117 passed`.

**Why this one is dangerous rather than merely wrong.**
The killed run's log contains zero failures, so every probe that hunts for failure text reads it as clean, and the harness's own green sits on top of it.
The only tell is an *absence* — the verdict line that never arrived.

**What to do.**
Run any suite whose result you will act on in the FOREGROUND, with a generous `timeout`.
Capture the subject's own status immediately (`ec=$?` on its own line) rather than a launcher's.
Require the SHAPE of a verdict — the runner's summary line, `N passed`, a `CHECK_EXIT=` you wrote yourself — and treat its absence as a failed measurement, never as a pass.
A grep for failures is fail-open against this class by construction.

Where you genuinely need the suite in the background, use the harness's own background mode (`run_in_background`) for the suite itself rather than `&` inside a shell, and still require the verdict line before believing the exit code.

Related: [[a-control-must-match-the-probes-shape]] on never reading an exit status off a `;`-joined line, [[an-inflight-verification-dies-with-its-seat]] on a log that just stops, [[a-tail-window-is-not-a-failure-report]] on printing markers rather than a tail, and [[batching-launches-into-one-shell-untracks-them-all]].
