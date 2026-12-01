---
name: a-success-predicate-cannot-gate-a-bounded-attempt
description: A done-check that decides "the work ran" from a SUCCESS counter refuses a correct close exactly when a bounded attempt legitimately finds nothing — gate on the ATTEMPT counter, and never let the session being judged rewrite the predicate
scope: global
metadata:
  type: feedback
---

When a system records an attempt and its outcome in **two** counters, a gate must choose which one it means, and "did this run?" is the ATTEMPT counter every time.
**A predicate written over the SUCCESS counter silently also demands a successful outcome**, so it refuses a correct close in precisely the case the work was designed to tolerate: a bounded attempt that ran, spent its allowance, and legitimately found nothing.
The failure is invisible while every attempt happens to succeed, and it surfaces the first time one does not — which is to say, after the gate has already been reviewed and merged.

The tell is the gate's own error message contradicting the rows. Read it against the data before believing it.

**Measured 2026-11-10**, closing a three-name pilot whose authority was "at most two searches per name".
The done-check decided "the pilot has run" as `rebrand_pass_count >= 1` and failed with `these pilot names have run no rebrand search yet: ['lunawax.com']`.
That name read `rebrand_pass_count = 0`, `rebrand_pass_attempts = 2`, `rebrand_pass_grant = 2`: it had run **both** authorised searches and neither answer came back usable.
The sole writer of those columns documented the split in terms — it stamps `attempts + 1` inside the admitting `UPDATE` because "an attempt is a unit of SPEND, so a name whose answer never parsed must not be re-asked", and raises `count` only when a pass "came back usable AND was durably applied".
The arc's own earlier measurement said 15 of 20 names return no candidates at all, so the diverging case was the COMMON one, not an edge.

Two consequences, and the second is the one with teeth:

- **Gate on `attempts >= 1` for "it ran", or `attempts == grant` for "it is exhausted".** A success counter belongs in a report, never in a liveness or completion predicate. Ask of any such gate: what reading does it give for a correct run that found nothing?
- **The session the gate judges may not rewrite it.** Once the predicate is the only thing standing between you and your own `completed`, editing it is a gate reading its verdict from the gated party — see `[[a-gate-may-not-read-its-verdict-from-the-gated-party]]`. Record the defect, leave the lane open, and let the next session fix the predicate. A lane left open is recoverable; a lane closed on a predicate you relaxed to pass yourself is not.

A gate whose accept direction is recorded as UNPROVED is a prediction about an artifact that does not exist yet — `[[a-guard-must-be-satisfiable-not-just-failable]]`. This one said so in its own header ("half 2's accept direction is UNPROVED and cannot be proved until the pilot has actually run") and was still wrong in a way nobody could have caught by review, because the fact it needed was not in the diff.
