---
name: an-inherited-trap-may-name-the-wrong-function
description: A brief's named trap ("calling X twice throws") may describe a SIBLING of X; re-measure the function it names, because the correction usually makes the design simpler
metadata:
  type: feedback
scope: global
---

A brief that hands you a TRAP — "a second listener calling `applier.rollback` for the same transaction throws `no transaction <id> on this page`" — names a function AND a behaviour, and the two can belong to different functions.
Re-read the named function's body before designing around it.

**Measured 2026-11-29, your-extension-project G4-3 part 2a.** `rollback` opens `if (!h) return`, so it is IDEMPOTENT on a transaction it no longer holds; the quoted throw lives in `get`, which `holdLease`, `settle`, `observe` and `correct` call and which `rollback` never calls.
The inherited trap was true of the module and false of the function it named.

**Why this costs more than an ordinary stale fact.**
A trap is a prohibition, so believing it makes you design AROUND something, and the detour is invisible afterwards: the roundabout design compiles, reviews and tests exactly as well as the direct one.
Here the detour would have been a no-op `rollback` effect passed to `endPreview` (an effects object that lies about what it performs) or a change to a shared `applier.ts` three sibling seats read.
The correction made the wiring SIMPLER — register the listener, let it perform the real rollback, and let the existing guard make the other listener inert — which is the usual direction, because a trap inflates the apparent cost of the straight path.

**What to do.** Open the named function and read its first three lines; that is where an early return or a throw lives.
Then state in the code comment which of the two you measured, in the form "either order is SAFE … but only this one keeps X honest", rather than repeating the claim you just disproved.
Correct the record in the SAME change — the plan entry, the handoff, whichever artifact carries it — because the next reader inherits the trap, not your reasoning.

Related: `[[an-inherited-environment-fact-is-a-stale-measurement]]`, `[[a-briefs-cause-plus-wait-is-a-hypothesis-you-can-sit-inside]]`, `[[reproduce-a-reviewers-claim-before-acting-on-it]]`.
