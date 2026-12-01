---
name: a-coverage-ledger-keyed-on-a-free-text-id-reads-full-while-covering-nothing
description: A per-item outcome ledger keyed on a hand-typed id counts rows, not coverage, so a mistyped key set reads as complete while intersecting the real items in nothing
metadata:
  type: feedback
scope: global
---

A ledger that records one outcome per reviewed item under a hand-typed key (`loop.py finding record --id <id>`, a requirement-to-test map, an exemption list keyed by name) reports the ROW COUNT, and a row count is not a coverage count.
Type the key wrongly for every item and the report reads exactly as it reads when the work is complete: the number of rows equals the number of items, each row carries a real severity, a real file and a true note, and nothing in the summary compares the key SET against the items' own ids.

**Why:** the id's shape is usually derivable from the artifact and is usually NOT what a human would write.
In `codex-converge` a finding's id is `<lens job name>#<index>`, and the lens job name carries the stage prefix the verdict filename shows (`implB.r1.review-correctness.json` -> `review-correctness#0`), so the natural spelling `correctness#0` is a stray.
Measured 2026-11-23 on the your-project practice-window arc: seven rows recorded across two seats, `finding report` reading `implB:1 7` with three high and one intentional, and `close-round` refusing with `7 of 7 finding(s) carry no outcome` and naming all seven real ids — the predecessor's brief had prescribed the wrong spelling and its own five rows were strays, inherited and repeated.
The store was append-only with last-write-wins per `(arc, track, round, id)` and offered only `record` and `report`, so appending the corrected ids would have left seven dead keys double-counting the round to fourteen.

**How to apply:** derive every id from the artifact before recording — list the verdict/spec files and read the key off the filename or the job field, never off a brief, a sibling's note or your own memory of the convention.
Read a coverage gate's refusal for the NAMES it prints, not for its count, because the names are the only place the two sets are compared; a refusal listing ids you did not type is telling you your whole key set is disjoint, not that one row is missing.
Repair a mistyped key IN PLACE rather than re-recording beside it when the store has no amend, take a backup, and verify in BOTH directions from the file as written: the new id set exactly equals the derived set, zero old ids survive, the line count is unchanged and every other line is byte-untouched.
A brief that hands the ids forward as literals hands the typo forward too — `[[an-inherited-environment-fact-is-a-stale-measurement]]`, `[[record-the-review-row-before-closing-the-round]]`, `[[a-guard-must-be-satisfiable-not-just-failable]]`.
