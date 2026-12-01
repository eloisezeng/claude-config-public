---
name: a-task-notification-reports-the-last-commands-exit
description: "A background-task completion notification reports the exit status of the LAST command in the chain, not the suite's — and believing it makes you RE-RUN a job that is still holding its exclusive resources"
metadata:
  node_type: memory
  type: reference
  scope: global
---

`run_in_background` reports `(exit code N)` for the **backgrounded shell line as a whole**, which is
its LAST component's status. Any line that ends in an `echo`, a `tail`, or an append of a captured
code therefore reports **0** no matter what the suite did — the same defect as reading `$?` off a
`;`-joined line ([[a-control-must-match-the-probes-shape]]), one level up, and harder to see because
the notification arrives as authoritative-looking prose ("completed (exit code 0)") rather than as a
shell status you knew you were reading.

Measured three times in one arc on your-other-project (2026-09-07/08), **twice over a genuinely red
vitest suite that the notification called exit 0**, and twice again on your-project (2026-11-19).

**A `&` inside the backgrounded line is the sharper form: it detaches the real work entirely.** The
harness then tracks only the launcher, which exits immediately, so the notification says "completed"
within seconds while the suite runs on unobserved — and the markers you told it to append do not
exist yet, which is the tell. Run the long job AS the tracked background command; never put it behind
`&` inside one.

**The expensive consequence is not the wrong status, it is what you do next.** Believing "completed",
I re-ran the same Playwright suite. The first run was still alive and still holding all four of the
harness's dev-server ports, so the repo's own port preflight refused the second run with exit 1 and
**no test summary whatsoever** — a red whose subject was the collision I had just caused, wearing the
costume of a branch failure. A job that holds an exclusive resource (ports, a lock, a database, a
worktree) makes this self-inflicted: the re-run cannot help but accuse the wrong party. So before
re-running anything on the strength of a completion notice, require the job's OWN marker to be
present, and where it is absent treat the job as LIVE — two samples of its log size, or `lsof` on the
resource, settle it ([[an-inflight-verification-dies-with-its-seat]]).

The fix for the status itself is to make the suite's own status an artifact inside the log, and read
only that:

```bash
npm test > /abs/path/run.log 2>&1
ec=$?                                  # its own line — zsh has no $PIPESTATUS
echo "NPM_TEST_EXIT=$ec" >> /abs/path/run.log
```

then `grep -E 'NPM_TEST_EXIT=' /abs/path/run.log`. Never the notification, and never the summary
line — a run can print a passing `Tests` line and still exit non-zero on a worker crash, and a
stack trace in the log can equally be a **passing** test's asserted stderr, so the appended code is
the only thing that answers the question actually asked. Write the marker to a file SEPARATE from the
run's own log where the run may truncate or reopen it: my second run opened the shared log fresh, so
a grep that had printed the previous run's summary a minute earlier printed nothing.

This generalizes: whenever a wrapper reports a status you did not compute, ask which process it
actually observed ([[verify-claims-against-artifacts]]).
