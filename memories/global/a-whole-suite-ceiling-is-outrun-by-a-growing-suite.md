---
name: a-whole-suite-ceiling-is-outrun-by-a-growing-suite
description: A hand-written whole-suite wall-clock ceiling is outrun by a suite that GREW, and the red it produces names NO failing test ("167 passed, 17 did not run"), so it reads as somebody else's regression — read the dropped bucket before attributing it, then DERIVE the bound from the suite on disk and refuse a derived zero, which the runner reads as no limit at all
metadata:
  type: reference
  scope: global
---

A per-test timeout and a whole-suite ceiling are two different bounds, and only the first one names its victim.
When the per-test bound fires, the report names the test.
When the whole-suite ceiling fires, the runner stops starting work and reports a count of tests that NEVER RAN, with zero failing assertions anywhere.

Measured 2026-11-29 on the `your-extension-project` extension suite (lane `handoff-your-extension-project-fanout-g5-g6-05a61107`).
The first run on a freshly merged tree read:

    Timed out waiting 300s for the test suite to run
    167 passed (5.0m)
    17 did not run

That shape is the costly one, because it is a loud red at the WRONG SUBJECT — `[[a-missing-check-may-fail-loudly-at-the-wrong-subject]]`.
It arrives at the end of a merge, so the obvious reading is that the merge broke something, and the next reader debugs a diff that did nothing.
Read the dropped-test bucket FIRST and prove your own side added no spec file before attributing such a red to a change.

**The constant was inside the machine's own noise band, which is why it could not do its job.**
The same suite, after the fix and with nothing else running, read `184 passed (4.0m)`: MORE tests in LESS wall clock.
The earlier 5.0 minutes was 167 tests under concurrent load from sibling gate steps.
A ceiling set near a healthy run's measured duration therefore fires on healthy runs under load, and is useless for the wedge it exists to catch — a hang in setup or teardown, or a worker that stops making progress, neither of which the per-test timeout can see.

**Derive the bound from the suite rather than enlarging the constant.**
`PER_TEST_TIMEOUT_MS * Math.ceil(SPEC_FILES / WORKERS)`, with the spec files counted on disk when the config loads, grows with the suite and needs no edit when it does.
This is not "a bigger number": every test is still individually bounded and still reported as itself, and the whole-suite bound is left to cover only what that cannot see.
State the hole the derivation leaves — it grows with FILES, not with tests added to existing files — next to the arithmetic.

**Refuse a derived ZERO at config load.**
Playwright reads `globalTimeout: 0` as NO LIMIT, so an empty or mis-resolved directory turns the derivation into a fail-open that is strictly worse than the constant it replaced.
Throw there instead, naming the directory that was empty.

**Pin it with a second, different walk.**
The pinning test counted the spec files with `readdirSync(..., { recursive: true })` where the config uses its own recursive helper, so the test cannot pass by sharing the subject's bug — `[[an-expectation-composed-from-the-subject-cannot-see-its-defect]]`.
The mutant restoring the literal was armed in an isolated `git archive` copy, never in the tracked tree — `[[never-arm-a-fault-in-an-auto-syncing-tree]]` — and killed by the one case written for it (2 pass, 1 fail), with the tracked file asserted unchanged in the same script.

Related: `[[wall-clock-ceilings-measure-the-machine]]` on why the constant measures the host, `[[changing-the-worker-count-moves-every-wall-clock-ceiling]]` on the other input that silently retimes it, and `[[a-red-suite-with-no-failing-test-lost-a-worker]]` on the OTHER cause of a red with no failing assertion — the two are told apart by the dropped-test count, which this one reports and that one does not.
