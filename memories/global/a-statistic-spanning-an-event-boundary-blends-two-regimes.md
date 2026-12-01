---
name: a-statistic-spanning-an-event-boundary-blends-two-regimes
description: A period total that spans a known event boundary (a drop, a deploy, a cutover, a switch being thrown) is a blend of two regimes and describes neither — take two readings that BRACKET the boundary and report the delta, because the period average reads as a damning fact about the regime you care about
metadata:
  type: feedback
  scope: global
---

When a system's behaviour changes at a known moment — a drop lands, a deploy ships, a feature is
switched on, a cutover happens — any statistic computed over a period that CONTAINS that moment is
an average of two different systems.
It describes neither of them, and the direction it fails in is the damaging one: the regime you
care about is usually the shorter, later one, so the longer earlier regime dominates the average
and the number reads as a verdict against the thing you just changed.

**Take two readings that bracket the boundary and report the DELTA between them.**
One reading taken shortly after the event cannot answer a question about an hour; it answers a
question about those few minutes, and quoting it as though it answered the hour is the same error
in miniature.

**Why:** measured 2026-11-13 on a `.com` drop lane. A reading nine minutes after the drop said
1,910 of the day's 117,716-name cohort were answered, and that only about 2.4% of the day's
roughly 80,000 answers had gone to the cohort — which reads as "the lane is working hard and is
pointed at the wrong names", and I wrote exactly that.
A second reading sixty-six minutes after the drop showed the cohort's answered count up by 6,615
and the all-names count up by **exactly 6,615**, so in the hour after the drop every single name
the lane answered was a drop name.
The 2.4% was real arithmetic over a period in which the lane could not have worked on the cohort
at all for the first ten hours, because those names were not yet droppable.
The honest finding was the opposite of the one the period average told me.

**How to apply:**

- Name the boundary BEFORE choosing the window, and make every window either wholly before or
  wholly after it. A window that straddles it needs splitting, not reporting.
- Report the delta between two bracketing readings. Keep both raw readings with their timestamps
  so the split is reproducible and so a later reader can re-cut it.
- An exact EQUALITY of two independently-counted deltas is what licenses "every one of them"
  rather than "most" — that is a difference of two counts, which is checkable, where a ratio is
  not. Prefer the comparison that can come out exactly equal.
- Where the pre-boundary regime is large, say what it was doing and why, rather than letting it
  sit in the average unexplained. "It worked the backlog until the names were droppable" turns a
  suspicious 2.4% into a correct description.
- Related: a configured limit is not a rate — `[[a-setting-is-not-a-rate]]`. A symptom inside a
  periodic cycle needs an in-window look — `[[reproduce-cyclic-symptoms-inside-their-window]]`.
  An observation must state the regime it was made in — `[[a-load-flake-names-the-regime-it-was-measured-in]]`.
