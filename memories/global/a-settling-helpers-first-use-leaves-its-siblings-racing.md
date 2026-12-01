---
name: a-settling-helpers-first-use-leaves-its-siblings-racing
description: A helper written to settle a race is applied to the one reader that went red, leaving every sibling reader of the same value still racing, and the cure's own name is the grep that finds them.
metadata:
  type: feedback
scope: global
---

When a race is cured by writing a SETTLING HELPER — one that waits on the product's own
completion predicate and then re-reads — the helper gets applied to the reader that went red
and to nothing else, because the fix was authored from a failure report naming one case.
Every sibling reader of the same value stays on the raw read and keeps the original rate.

The tell is free and exact, so take it in the same change that writes the helper: grep the
file for the helper's name AND for the raw read it wraps, and require the raw read to appear
only inside the helper's own body. Two call sites of the helper against one bare call of the
raw read IS the finding; no reasoning about which readers "need" settling is required, since
a reader that cannot race loses nothing by waiting on a predicate that is already true.

Expect the surviving instance to surface much later, in another window, as a failure that
accuses whatever change happened to be in flight — the raced value arrives late, the
comparison differs, and the difference reads as the NEW work having drawn or written
something. Measure the rate before attributing it: a red in a suite your change cannot reach
is a claim about the rate, not about the diff.

Measured 2026-11-30: `two-sites.spec.ts` held `settledextSurfaces`, written the previous day
with the race documented in its own comment, used at R-128's two reads and not at R-125's
`before`. One red in four runs before the one-line fix, eight green in eight after, and the
first reading of it was as a regression in a server-only commit.

Related: [[fix-the-class-not-the-reported-instance]], [[an-intermittent-failure-is-a-rate-not-an-environment]],
[[a-low-rate-flakes-cure-is-proved-on-a-deterministic-upstream-observable]],
