---
name: a-briefs-inertness-claim-chooses-your-fixture
description: a brief saying "this rule will refuse nothing in today's data" silently selects which path your fixtures drive, so re-measure it first — an inert premise steers every test onto a synthetic path and ships the live one unexercised
metadata:
  type: feedback
scope: global
---

A brief that tells you a new rule is INERT — "expect it to refuse nothing in today's data and say so plainly rather than discovering it late" — reads as a courtesy, a prediction you are being spared the work of making.
It is not.
It is a decision about your FIXTURES, taken before you arrive, because a rule that can refuse nothing has no real input to be driven with, so every test is built on whatever synthetic path is cheapest.
If the premise is wrong, the rule is live for real users on a path no test touched.

Measured 2026-11-30 on `your-university_scheduler`: the dispatch for a pass/fail credit rule stated that "a transcript event is hardcoded `isPF: false`" and listed the lane that would have fixed it among the OPEN ones.
Both halves were false at the branch point.
`public/app.js` reads the registrar's P and NP grades through `transcriptPassFailByTerm`, and that lane read `status: completed`.
The rule therefore refuses a real student's course today, and every fixture was rebuilt onto the transcript path instead of the planned-course path the premise implied.

How to handle one:

- **Re-measure the inertness claim before writing the first fixture**, not before merging. It costs one grep for the field's reader and one `grep '^status:'` on any lane the brief says is still open. The claim's own evidence is usually a COUNT over stored data ("291 of 291 carry no letter"), which is a claim about one store and says nothing about the OTHER producer that reaches the same gate.
- **A brief citing a lane as open is quoting a snapshot.** A predecessor's lane list is as old as the moment it was written, and the lane most likely to have moved is the one whose work would falsify the brief.
- **If the premise holds, say so with the measurement**, and the fixture question is still live: an inert rule needs a fixture that would FAIL if the rule ever became reachable, which is the only thing standing between it and a silent regression the day the data changes.
- Related: `[[an-inherited-environment-fact-is-a-stale-measurement]]` · `[[a-chosen-options-premise-may-be-false]]` · `[[an-inherited-escalation-needs-its-premise-re-measured]]`
