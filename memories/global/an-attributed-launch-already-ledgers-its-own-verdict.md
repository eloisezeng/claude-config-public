---
name: an-attributed-launch-already-ledgers-its-own-verdict
description: An attributed run-codex.sh launch ledgers its own verdict, so a follow-up loop.py review record is refused as a name collision; only the per-finding outcomes are owed.
metadata:
  type: reference
scope: global
---

An attributed `run-codex.sh` launch (`--arc/--track/--round`) re-executes itself under `loop.py run`, and that wrapper **ledgers the verdict itself**, under the job's name.
A later `loop.py review record` for the same track and round is therefore REFUSED, not idempotent: it names the verdict path it already wrote and says "a review of this round already carries that name and ended successfully", because two verdicts under one name would mint one finding id for two findings.

So the chain a panel owes is **not** launch → record the review → record each finding.
The review half is already done the moment the launcher exits, and the only thing owed before `close-round` is **one outcome per finding**.

The job NAME is `<track>-r<round>` whenever no `--name` is passed, so the ids are `<track>-r<round>#<index-in-that-verdict's-findings-array>` — `correctness-r2#0`, not `correctness#0`.
A bare track spelling writes rows that close nothing.

**Why:** reading the refusal as a failure wastes a round of calls hunting a flag, when the real signal is that the work is already done.
Read `<arc>/jobs.jsonl` for the names the launcher used rather than guessing them, and go straight to `loop.py finding record`.

Measured 2026-11-30 on arc `2026-12-01-example-gates`: both round-2 lenses were already ledgered as `correctness-r2` and `test-quality-r2` before any `review record` was attempted, and both attempts were refused.

Related: [[a-verdicts-findings-and-the-verdict-itself-are-two-bindings]] · [[a-coverage-ledger-keyed-on-a-free-text-id-reads-full-while-covering-nothing]] · [[record-the-review-row-before-closing-the-round]]
