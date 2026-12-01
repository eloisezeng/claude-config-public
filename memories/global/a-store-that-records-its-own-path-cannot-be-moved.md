---
name: a-store-that-records-its-own-path-cannot-be-moved
description: A ledger store that writes its own absolute location into every row is orphaned by moving the store, while sibling stores that imply their location survive the same move — so the gate reports "nothing was ever dispositioned", which is byte-identical to a real undispositioned arc and invites you to either redo recorded work or route around the gate
scope: global
metadata:
  type: feedback
---

When a tool keeps several stores side by side in one directory, ask of EACH one whether it records the directory's path **inside the data** or merely **by living there**.
The two survive a move differently, and the ones that survive are the ones you will check.

**A store whose rows carry an absolute path is keyed on a value the move invalidates.**
Every row still holds its content, so reading the file shows the work was done; the LOOKUP, which compares the row's recorded path against the path you passed, matches nothing.
The gate built on that lookup then reports the strongest possible version of the wrong thing — not "I cannot find the records" but "these findings carry no outcome" — and that sentence is byte-identical to a genuinely undispositioned arc.

**Measured 2026-11-03, codex-converge arc `shelf-arc`.**
`loop.py converge` refused with "2 of 2 / 2 of 2 / 1 of 1 / 3 of 3 finding(s) carry no outcome" across four closed tracks of an arc that had already merged and deployed.
All eight were in fact recorded `fixed`, and reading `outcomes.jsonl` found every one of the eight named ids present with its note.
The cause: `outcomes.jsonl` writes `"arc": "<absolute path>"` into each row, and `outcomes_for_round` keys on `canonical_arc(row.arc)`.

**Count the path-bearing stores before you conclude only one is hit.**
That 2026-11-03 reading stopped at the `arc` field and recorded that `jobs.jsonl` carries no path, so only the outcome rows were orphaned.
Measured again 2026-11-23 on arc a private project's id, copied the same way out of a retired job tmp: `jobs.jsonl` carries FIVE absolute-path fields — `out`, `verdict`, `log`, `levers`, `profile` — and `unledgered_verdicts()` matches a verdict file by the realpath of a review start event's `out`.
So the same copy orphaned the jobs ledger too, in a second and differently-worded way: `converge` reported nine verdict files "named by no ledgered review", which reads as nine reviews somebody forgot to record rather than as one directory that moved.
One copy, two stores, two unrelated-sounding refusals, 45 and 42 affected rows.

**A second key can be stale in the same store without moving anything.**
In the same arc, nine outcome rows were written with `findingId` = the bare index (`"0"`, `"1"`) while `outcome_coverage` matches on the full `<lens>-r1#<index>` that `finding_id()` mints.
They were strays, and a stray does not refuse — by design, because refusing on one would make a round permanently unclosable.
So the store read as complete, the gate counted none of them, and only the tracks whose rounds reported findings showed it at all.
Ask of any "all recorded" claim which SPELLING of the id the gate compares, not just whether rows exist.

**The two wrong moves this invites are opposite and both expensive.**
Redoing the work the gate says is missing spends a full round re-deciding findings that were already decided, and writing a second disposition for a finding that has one is a corrupt ledger rather than a slow one.
Routing around the gate — a fresh arc directory, a flag, a hand-written artifact — discards the one check that the arc closed everything, which is exactly the check `[[a-precondition-guard-cannot-gate-the-last-step]]` exists for.

**How to apply**

- Before believing a store-backed gate's "this was never recorded", **open the store and search for the ids it names**. Presence with a stale key is a different fact from absence, and only one of them is work.
- When you move or copy such a directory, **repair the key, not the content**: rewrite only the recorded path, keep the old value in a new field so the move stays legible, and assert in the same script that every row's identity, outcome and note are byte-identical before and after.
  The rewrite is not merely the cheaper repair, it is usually the ONLY one: re-recording what the gate says is missing is **mechanically refused** once the round is closed, because a closed round has written its profile and levers and admitting a job now would open the next round's gate over unmeasured work. Measured 2026-11-24 on arc `outreach-listing-links`, a third reproduction of this class: `review record` exited 5 for all five closed tracks, and the sixth refused differently again — the preflight round already held a review of that name whose `out` named the dead directory, and two verdicts under one name would mint one finding id for two findings. So the refusal that looks like "you forgot to record this" and the repair that looks obvious are both pointing away from the one-line fix.
- When you WRITE such a store, prefer implying the location to recording it. A row that says where it lives is a row that can lie about where it lives, and nothing in the file can tell you it is lying.
- Related: `[[verify-claims-against-artifacts]]` — the refusal is a claim about a lookup, and the artifact is the file.
