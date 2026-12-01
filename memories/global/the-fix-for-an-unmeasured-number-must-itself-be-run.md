---
name: the-fix-for-an-unmeasured-number-must-itself-be-run
description: "Discharging a \"this number carries no query\" finding by WRITING the query ships a fresh unmeasured number per row, and the plausible-looking query is wrong more often than not — run every one and paste its RAW output beside the derivation, because a query written from the number is composed from the answer it is supposed to produce"
metadata:
  node_type: memory
  type: feedback
  scope: global
---

A finding of the form "this count is asserted without the query that produced it" is discharged by writing the query.
Writing it is not discharging it: a query authored FROM the number is composed from the answer it is meant to derive, so it looks right and the document now carries the same unmeasured claim wearing a command's costume — one per row, which is worse than the single bare number you started with.

**Run every query before it ships, and record its RAW output beside the derived number**, as two separate columns:

| Count | Query | Raw output | Derivation |

The raw column is what makes the row checkable, because the gap between raw and derived is where the mistake lives. Three shapes recur there:

- **A table's row count is not its line count.** A markdown table of N data rows greps as N+2 lines (header plus separator). The honest row is `23` raw and `23 - 2 = 21` derived, never a query doctored until it prints 21.
- **A symbol grep counts definitions and prose.** Call sites = hits − definition lines − the COMMENT that mentions the symbol. One comment mentioning a function by name inside backticks is enough to make a call-site count off by one, and off-by-one is the error a reader cannot see.
- **Structurally identical loops are not semantically identical.** Three sites matching one pattern split by what their BODY calls; the discriminator is a second read, not a cleverer regex. Say so in the derivation rather than pretending one grep decided it.

Then make the numbers self-checking: have the completion guard re-run the queries and fail on a disagreement with the table. A count that moves is a reader added or removed, which is information; a count that cannot move is a document that goes stale with nothing able to notice — the exact fate of the stale line numbers that usually prompted the finding.

Measured 2026-11-25, your-university_scheduler: four reachability derivations written into a spec to discharge a finding, **three of my four first drafts wrong** until each was run — the 21-row inventory read as 23, the call-site count needed one comment mention excluded as well as two definitions to give 7 rather than 8, and of three identical-looking raw-term loops only two were actually raw because the third routed through the shared helper.

The same discipline applies to a reason: `[[verify-claims-against-artifacts]]`, and when the fix replaces an asserted reason with a measurement, measure the thing the claim rests on rather than a proxy — see `[[an-inherited-environment-fact-is-a-stale-measurement]]` and `[[a-setting-is-not-a-rate]]`.
