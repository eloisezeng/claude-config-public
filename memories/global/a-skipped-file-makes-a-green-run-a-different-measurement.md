---
name: a-skipped-file-makes-a-green-run-a-different-measurement
description: A suite's green run can be green because the failing file was SKIPPED — an environment-gated file runs only when its variable is set, so the default run's pass is about a smaller set; read the skip COUNT before calling a red a flake, and expect the cheap pre-check and the real gate to differ in ISOLATION, not only in coverage
scope: global
metadata:
  type: feedback
---

A gate failed one step with 17 of 5,888 tests red.
I re-ran the suite by hand, read `366 passed | 1 skipped`, exit 0, and had the word "flake" half-written.
**The one skipped file was the file that had failed.**
It runs only when `TEST_DATABASE_URL` is set, which the gate sets and a bare `npm test` does not, so my green run never executed it.

A green run that did not execute the failing file is a SECOND MEASUREMENT OF A SMALLER SET, never a refutation of the first.
The skip count is the tell, and it is one line away from the pass count in every runner's summary, which is exactly why it is read as reassurance rather than as a gap.
So: before attributing any red to the machine, name the file, and confirm your own run EXECUTED it — under the failing check's own environment, not yours — `[[absence-needs-a-probe-that-could-see-presence]]` · `[[verify-in-the-consumers-condition]]`.

The same incident carries the structural half, which is where the red actually came from.
Two checks over one tree are usually compared on COVERAGE — the fast one runs fewer steps — and that framing hides the axis that matters: **ISOLATION**.
The real gate ran the suite against its own dedicated database and port block under an exclusive `flock`, its header naming the reason (the suites `TRUNCATE` before every case, so two runs destroy each other).
The cheap pre-push check ran the SAME suite with no override and no lock, against the shared default database every sibling worktree uses — `grep -nE 'flock|lock'` over the hook returned zero matches.
A pre-check that is weaker in isolation reds for causes the gate is immune to, and its message names none of them: deadlocks, `violates foreign key constraint` on a parent row that vanished, rows written then read back empty.
The obvious reading is that your branch broke the store.

Measure it as a RATE on single cold invocations and the cluster shows: three reds inside six minutes, then six consecutive greens on both the shared and a fresh database, with 55 foreign browser processes visible at the edge of the window — `[[an-intermittent-failure-is-a-rate-not-an-environment]]`.
Sampling the database DURING a later green acquits nobody; by then the co-tenant has stopped.
