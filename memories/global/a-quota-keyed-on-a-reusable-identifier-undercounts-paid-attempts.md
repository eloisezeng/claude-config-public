---
name: a-quota-keyed-on-a-reusable-identifier-undercounts-paid-attempts
description: Charging a quota per request identifier undercounts when a retry reuses that identifier, so the charge attaches to the paid attempt and the row holds a count plus an instant per charge
metadata:
  type: feedback
scope: global
---

When you make a failed operation COST something, the charge attaches to the paid ATTEMPT, never to the request identifier, because a retry is designed to reuse that identifier and one row cannot hold two charges.

The shape is always the same. Idempotency per request identifier is a correctness rule: the same call arriving twice must not be charged twice. A retry after a failure looks identical to that case and is not it, because the second call genuinely runs the paid work again. Code written for the first rule charges the second for free: the row's `counted` flag is re-written rather than added to, so one identifier buys an unbounded number of paid operations while the quota moves once.

Three things follow, and the first two are invisible until the third is asked.

A flag becomes a COUNT. The insert charges one, a take-over charges one more, a failure that must be charged keeps its own, and any other failure refunds only the attempt that made it. Rename the TYPE's field even when the column keeps its name (`counted` -> `chargedAttempts`), because the compiler is then the census of its readers, and every reader asking "did this count at all" has to say `>= 1` rather than `== 1`. One of mine told the person a twice-charged request was free.

A count needs an INSTANT per charge, or the rolling window is wrong. A row carries one timestamp, so N charges share it. Leaving it at the first attempt dates a charge made hours later in the past, and it leaves the window early: that is a hole in the quota. Moving it forward to the attempt being charged dates the row's earlier charges later than they happened, which holds them a little longer than fair — the direction that cannot be exploited. Only one stored row per charge is exact; say which you chose and why, in the code.

Ask the question that finds all of this: **who else can repeat the paid operation under this same key?** Grep the client for the retry's own identifier (mine was commented "a retry reuses the request id"), and the server for every statement that re-opens a finished row. A quota is the only thing standing between a person and an unbounded third-party bill, so its arithmetic is worth a reachability census rather than a reading.

