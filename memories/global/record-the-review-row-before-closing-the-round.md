---
name: record-the-review-row-before-closing-the-round
description: loop.py close-round permanently blocks the review record row the same round's verdict still needs, and there is no reopen or force
metadata:
  type: feedback
scope: global
---

In `codex-converge`'s `loop.py`, a round's bookkeeping has THREE rows and only one legal order: `review record` (the verdict file exists and belongs to this track/round), then `finding record` for every finding, then `close-round`.
Closing first is irreversible. `close-round` writes the profile and the lever record, and `review record` afterwards refuses with "this round is already CLOSED: a job admitted now would be work no artifact accounts for", while `close-round` itself refuses until every finding carries an outcome — so the natural reading, that findings come first, lands you in a state with no way out.
There is no `--force` and no `reopen` on either subcommand (measured 2026-11-23: `--help` on `review record`, `close-round` and `converge` offers none).

**Why:** the verdict then stays permanently UNLEDGERED as a review, and `close-round` says plainly that `converge` will refuse until each unledgered verdict is recorded. The only remaining moves are to leave `converge` refusing or to record the row into a different track or a round that never ran, which is a false row the store then refuses to correct.

**How to apply:** at every panel, call `review record` the moment the verdict file lands, before reading one finding body. When you have already closed the round, do NOT mint a row under another track or an unlaunched round to make `converge` green — say in the handoff that this one verdict is unledgerable, name the ordering as the cause, and let the next seat see a true refusal rather than a false pass.
A lever that fires about this (L7, "jobs launched outside the scheduler") can be misleading: it reads the ARTIFACT, so it fires on a missing `review record` row even when the job was launched through `loop.py run` and has its own start record with a `reads_sha` and a `tree_status` hash. Reproduce which fact is actually missing before changing how jobs are launched — `[[a-declared-gate-command-may-never-have-been-run]]`, `[[absence-needs-a-probe-that-could-see-presence]]`.
