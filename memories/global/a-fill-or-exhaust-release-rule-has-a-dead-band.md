---
name: a-fill-or-exhaust-release-rule-has-a-dead-band
description: A rule that releases on "collected >= target OR input exhausted" is UNSATISFIABLE in the band where a capacity cap fills the collection below target and that same cap stops the walk before it can exhaust the input
metadata:
  type: feedback
scope: global
---

`[[a-guard-must-be-satisfiable-not-just-failable]]` says prove the guard CAN PASS.
This is the shape that most often cannot, and it reads as correct at both endpoints.

A batching rule of the form **release when `collected >= target`, else release when
`inputExhausted`** looks total: either it is full, or there is no more input.
It has a **dead band** whenever a third quantity — a per-period capacity, a slot count, a
remaining quota — caps how much the walk may collect.
The cap fills `collected` to exactly `cap` and then **terminates the walk**, so the walk never
reaches the end of the input and `inputExhausted` stays false.
Whenever `0 < cap < target` the rule is unsatisfiable, and nothing is ever released.
Both endpoints behave: at `cap == 0` the walk does not run and the input reads exhausted over an
empty pool; at `cap >= target` the target is met. **Only the middle is dead**, which is why a
review that checks "full" and "empty" passes it.

How to apply:

- When you see `collected >= target || exhausted`, ask what BOUNDS `collected` other than the
  input, then enumerate `cap == 0`, `0 < cap < target`, and `cap >= target` as three cases.
  Write the middle one as a test; it is the one with no coverage.
- Suspect it when the same cap appears on both sides of the arithmetic — the quantity that fills
  the collection is the quantity that prevents exhaustion. That coupling is the bug, not the
  numbers.
- The symptom from outside is a worker that **returns instantly and does nothing**, wake after
  wake, while every component reads healthy: the already-collected items re-admit through a
  no-cost fast path, refill the cap, and terminate the walk before any new work.
  An instant `no_op` next to a once-slow run of the same job is the tell.
- The state is often self-locking: growing the cap requires the released work, which requires the
  release. Nothing recovers it but a period rollover.

Measured 2026-11-15 on `your-other-project`: a `.com` cohort filing rule had `target` 100 from
`appraiserFinalistCountN` and 55 of the day's 100 slots already consumed, giving 45 fresh slots.
The admission walk banked exactly 45 purchasable names, stopped, and left 1,526 names unchecked,
so `collected` 45 was pinned below target 100 with `exhausted` false — and the day's drop of
123,715 names was never valued, through four hourly wakes that each returned in under a second.
The rule's own comment had considered the `cap == 0` endpoint and not the band.
Beware the near-miss diagnosis too: I first blamed a neighbouring constant (a daily buy target of
20) and had to read the expression to find the real one, so **name the value the code actually
reads** before explaining a stall with it — `[[verify-claims-against-artifacts]]`.
