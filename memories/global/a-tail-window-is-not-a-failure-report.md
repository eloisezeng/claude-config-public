---
name: a-tail-window-is-not-a-failure-report
description: "a fixed tail of a failing job's output is fail-open reporting — multi-line teardown noise evicts the assertion; and a redirected log shows only stderr until exit"
metadata:
  type: feedback
  scope: global
---

A runner that reports a failure as `tail -N` of the captured output is **fail-open
reporting**: the window is sized for the tidy case, and any process that prints
multi-line noise on the way out evicts the one line that names the cause.

Measured 2026-09-02 in `tests/run-all.sh`. `tests/handoff.test.sh` tears down ~20 seat
processes, and every shell job-control notice (`Terminated: 15`) reprints the seat's
whole inline script — about **12 lines apiece**. So `tail -20` was four teardown notices
and zero assertions: the runner said `FAIL ... (exit 1)` and showed nothing to act on.
Re-run by hand the suite passed (`EXIT=0`), which is the worst outcome — an unreproducible
red with no artifact, indistinguishable from flakiness. The fix is one line of the
REPORTER, not another test run: grep the captured output for the assertion markers, print
those FIRST, keep the tail after for context, and when there is **no** marker say so
explicitly with the exit code, so "the suite failed on its own" is a stated fact rather
than an empty box. Control it both directions on a fixture whose marker sits 300 lines
above the tail window: the old reporter shows only noise, the new one shows the marker.

**And a redirected log is empty until the process exits.** stdout block-buffers when it is
not a tty, stderr does not — so a live `cmd > log 2>&1` shows only stderr, and reading it
mid-run yields exactly the teardown noise and none of the results. A 0-byte log after 13
minutes is not a hang. Do not diagnose from a running redirect; wait for exit, or force
line buffering (`stdbuf -oL`, `script`, `PYTHONUNBUFFERED`).

**Why:** both failures in this session were invisible for the same reason — the channel
that should have carried the cause was structurally incapable of carrying it. Chasing the
subject before fixing the channel spends runs to learn nothing.

An assertion script carries the same defect in its own body, and there the printed count is
the lie. A script that DRIVES its subject between assertions (a click, a keypress, a state
write) throws out of that driving call the moment a defect removes the thing it reaches for,
which ends the run with a stack trace, no summary line, and every assertion below it
unevaluated. One defect then reports as one failure, and the number printed is not the number
measured. Route every driving call through a helper that names the step it could not take,
records it as a failure, and CARRIES ON, so the run reaches its own summary; the tell that
the helper was needed is a mutant whose predicted assertion never appears in the output
either way. Measured: one mutant gave 1 failure and a stack trace, and 4 failures with a
summary once driving reported instead of throwing — the missing three included the strongest
claim in the file, a twenty-four-case sweep of the rule the mutant broke.

**Where the reported text is a CONCATENATION of per-stage sections, the eviction is
certain rather than unlucky.** Stages run in a fixed order, so the tail of the joined
stream belongs to the LAST stage by construction — and the last stage is usually the
longest, because that is why it was put last. A reporter printing `output[-4000:]` of
eight joined suites therefore quotes the suite that PASSED, every time, and names neither
the failing stage nor its exit code. Measured 2026-11-30 in `scripts/mutate.py`: a
positive-control failure printed 4,000 characters of a 259-case Playwright run that had
passed, and the real cause — a typecheck-style assertion four suites earlier — was not in
the window at all. Two whole runs were spent on "the control fails and I cannot see why".
The fix is structural and not a bigger window: return one `(label, exit code, output)`
section per stage instead of one string, list EVERY stage's code so a reader can see what
ran, and quote only the failing sections' own tails. Give the all-passing case its own
sentence, because a run judged failed with no failing stage is a defect in the reporter
and not a verdict about the subject. The one-line reason beside a verdict is read from
the FIRST FAILING section, never scanned across the whole stream, or it can be attributed
to a stage that passed; and a stage with no test in it (a typecheck, a lint rule, a guard
script) prints no `✖` mark, so a reporter looking only for that mark says "a test failed"
about a run where no test ran.

**How to apply:** when a failure report gives you nothing to act on, fix the REPORTER
before re-running the subject. Related: [[a-control-must-match-the-probes-shape]],
[[verify-claims-against-artifacts]], [[unambiguous-status-and-logs]],
[[a-jobs-first-failing-step-hides-the-steps-behind-it]].
