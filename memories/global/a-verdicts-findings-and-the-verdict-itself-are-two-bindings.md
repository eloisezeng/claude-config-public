---
name: a-verdicts-findings-and-the-verdict-itself-are-two-bindings
description: loop.py finding record and review record bind different things, so a verdict can be fully dispositioned and still unledgered — and converge is arc-wide, so one track's open round blocks another track's merge artifact
metadata:
  type: feedback
scope: global
---

In `codex-converge`'s ledger, a verdict file has **two** separate bindings, and satisfying one says nothing about the other.
`loop.py finding record` attaches an outcome to each finding id; `loop.py review record` attaches the verdict FILE to a ledgered review.
A brief saying "record the outstanding verdict" is ambiguous between them, and the store will not disambiguate for you: `finding record` refuses a second row for an id that already carries an outcome ("exactly one outcome per finding"), so a duplicate attempt reads as a hard failure rather than as a no-op, while the unledgered verdict stays invisible until `close-round` prints its `UNLEDGERED:` warning or `converge` refuses.
Read the close's own warning text to find out which binding is missing.

Two consequences that cost a round each if you learn them late:

- **`review record` refuses a CLOSED round**, and the two bindings mint different ids — `finding record` used `<lens>#N`, `review record` mints `<lens>-rN#N` — so the verdict goes into the next OPEN round with a fresh set of outcome rows. Write each of those outcomes against the artifact that satisfies it *now* rather than restating the original disposition, because by then the code has usually shipped and the honest note names the shipped file and line.
- **`loop.py converge` is ARC-WIDE, not per track.** It refuses until EVERY round of EVERY track in the arc is closed with every triggered lever dispositioned. So a finished track cannot produce the `Convergence:` artifact its pull request needs while a sibling track — often one that already merged — has an open round. Close the sibling's residue first; it is usually one `close-round` plus one `lever` disposition.

**Also: a convergence artifact is pinned to a RANGE.** `converge --range BASE..HEAD` requires each range to be reviewed by a non-author, so an artifact produced over a documents-only range does not cover the implementation that lands later. Re-run it over the pull request's final range, and expect that to require a code review round you have not bought yet.

Related: [[codex-parallel-lenses-beat-serial-rounds]] · [[convergence-loop-speed-rules]] · [[a-precondition-guard-cannot-gate-the-last-step]] · [[verify-claims-against-artifacts]]
