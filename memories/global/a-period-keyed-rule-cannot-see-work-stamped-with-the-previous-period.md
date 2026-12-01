---
name: a-period-keyed-rule-cannot-see-work-stamped-with-the-previous-period
description: a rule keyed on the CURRENT period is blind to work stamped with the previous one, and where the work habitually crosses the boundary the rule is never true, not merely edge-case wrong
metadata:
  type: feedback
  scope: global
---

A predicate keyed on "today" — or this hour, this week, this run — is blind to work the producer
STAMPED with the previous period, and the question to ask is not "is there an edge case?" but
"where does the work usually finish relative to the boundary?"
Where it habitually finishes on the far side, such a rule is never true at all, and it reads
perfectly correct in review because every clause of it is right.

Measured 2026-11-09: a plan keyed "day D is complete" on `today`'s cohort, and two facts already on
record killed it with no new query. The producer stamps every row with the run's own injected UTC
day, and the last row of a day lands **00:44 to 02:06 UTC** — so at the moment a day completes,
`today` is already `D + 1`, a `today`-keyed rule finds no `D + 1` cohort, waits, and never looks at
`D` again. Every day, not an edge. The feature would have shipped and sent nothing, with a green
suite, because every test pinned a within-period fixture.

**How to catch it.** Ask of any period-keyed rule: which clock stamps the row, which clock reads it,
and what is the measured DISTRIBUTION of the gap? Then key the rule on the **stamped** period —
`max(stamp)` — and bound its age (today or yesterday, and nothing older) rather than keying it on
the reader's own period. The bound is what keeps "a quiet period sends nothing" true while still
admitting the normal boundary crossing; an unbounded catch-up reintroduces whatever staleness the
rule existed to remove.

**And derive the rule's COHORT from the same set its counter counts.** The same plan counted used
slots over score-rows-plus-failures but computed "who still owes work" over score rows alone, so an
item whose every attempt FAILED held a slot and was invisible to the owes check: the counter reached
its cap while the work was unfinished. One set, derived once, read by both halves.

Related: [[pin-the-clock-in-clock-dependent-tests]] ·
[[answer-five-written-questions-before-implementing]] ·
[[a-gate-may-not-read-its-verdict-from-the-gated-party]]
