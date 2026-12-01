---
name: scoping-the-selection-does-not-re-key-the-quota
description: A per-period requirement is spelled at TWO sites with different keys — the candidate scope and the budget's key — and fixing only the scope violates the requirement one layer down
metadata:
  type: feedback
scope: global
---

A requirement of the form "each period's N" lives at **two** sites with **different keys**: the
predicate that SELECTS the candidates, and the key the QUOTA is counted under.
Scoping the selection is the visible half and reads as the whole fix, because the quota's key is
usually a timestamp nobody thinks of as a scope — a `scored_on`, a `processed_at`, a `date('now')`
in a `GROUP BY`.
So the requirement ends up enforced at one layer and violated at the layer underneath, by exactly
the leakage the selection scope was added to stop: work for period D that completes after the
boundary is counted against period D+1 and consumes D+1's allowance.

**Why:** the two keys answer different questions — "which items may I pick?" against "how many have
I already paid for?" — and only the first one mentions the period in its name. A reviewer handed the
selection predicate confirms it is correct, which it is.

**How to apply:** when a requirement says *per day / per drop / per cohort / per batch*, name every
place the budget is counted and ask what each one is keyed on, BEFORE proposing a scope predicate.
Prefer re-keying the quota to the period itself over adding a second scope: one key is simpler than
two and takes the clock out of the arithmetic entirely, which makes the accounting idempotent across
restarts for free. Expect it to cost a per-clock-period ceiling that the old key implied as a side
effect, and state that cost rather than discovering it.

**The probe that settles whether the two keys currently differ** is to CROSS the processing stamp
against the arrival stamp and count the off-diagonal, never to read either column alone:

```sql
SELECT date(processed_stamp) AS processedOn, date(arrival_stamp) AS arrived, COUNT(*)
  FROM items WHERE <lane> GROUP BY 1, 2 ORDER BY 1 DESC
```

A diagonal-only result means the two keys agree *today* and prove nothing about the design; every
off-diagonal row is the requirement already being violated.
Measured 2026-11-16 on a `.com` drop pipeline: the appraisal pool was scoped by the SCREENING day
while the requirement was about the ARRIVAL drop, and over six screening days one covered two
arrival days (1,648 of 3,730 rows, 44.2%) and another was 100% foreign — with the foreign names
carrying the HIGHER mean signal score on the very key the cohort was ranked by, so they would have
taken about half the top slots. Reading either date column alone showed nothing.

Related: [[a-filter-applied-twice-needs-a-disagreeing-fixture]] is the same shape one level down (one
rule spelled at two sites, tested only once by the natural fixture); [[answer-five-written-questions-before-implementing]]
is where this question belongs in a spec.
