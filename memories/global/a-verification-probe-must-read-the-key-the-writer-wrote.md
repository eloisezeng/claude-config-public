---
name: a-verification-probe-must-read-the-key-the-writer-wrote
description: A probe keyed on the wrong field reports an empty set for a complete artifact, and a count that matches your expectation can arrive from a different key entirely.
metadata:
  type: feedback
scope: global
---

A completeness probe over a record store reads the store's OWN key names, confirmed from one real row before quantifying over the file.
A probe keyed on a plausible-but-wrong field reports zero members for a complete artifact, and that empty read is indistinguishable from the work never having happened.

**Why:** the dangerous half is the probe that AGREES with you.
Measured 2026-11-27: `loop.py finding record` had written all 22 round-2 findings; `grep -c '"round": 2'` returned exactly **22**, which was the expected number arriving from a match on the KEY SPELLING rather than on any id, and a Python probe keyed on `id` then returned **0 rows** for the same file, whose rows carry `findingId`.
Two probes of one correct artifact, wrong in opposite directions, one of them confirming the expectation it was written to test.

**How to apply:** print ONE row whole (`tail -1 | json.dumps`) and read the key names off it before writing the probe.
Then assert SET EQUALITY in both directions — `missing` and `unexpected` each reported as its own list — so a key the writer renamed shows up as every member missing rather than as a plausible total.
Distrust a count that equals what you expected hardest of all, and never let a `grep -c` over a structured store stand in for parsing it: a substring match cannot say which field it matched.
Related: [[absence-needs-a-probe-that-could-see-presence]] · [[a-control-must-match-the-probes-shape]] · [[a-guard-must-be-satisfiable-not-just-failable]] · [[verify-claims-against-artifacts]]
