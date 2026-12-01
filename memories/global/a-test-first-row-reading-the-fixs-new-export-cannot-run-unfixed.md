---
name: a-test-first-row-reading-the-fixs-new-export-cannot-run-unfixed
description: A test-first assertion that reads a symbol the fix will add crashes the file instead of measuring the defect; derive the row's population from an artifact that exists TODAY and read the new symbol through a function.
metadata:
  type: feedback
scope: global
---

A row written test-first naturally names the thing the fix will add — the new export, the new map,
the new field — and against the UNFIXED code that name is `undefined`. Two failures follow, and both
are invisible as failures.

The first is a CRASH, not a measurement: `ACCOUNT._NEW_MAP["key"]` throws a `TypeError` where the
file is a plain script, so the run exits non-zero with the new assertions never reached. Measured:
a browser test printed `356 PASS`, ZERO `FAIL` lines and exit 1, and the block the whole change was
about had not run. That is [[a-red-suite-with-no-failing-test-lost-a-worker]]'s shape arriving from
a different direction. Read the new symbol through a small function that returns `null` when it is
absent, so the absence is a NAMED failing assertion.

The second is worse because it reads as progress: if the row's POPULATION is derived from the new
symbol — `for (const x of ACCOUNT._NEW_LIST)` — the loop is empty against the unfixed code and every
behavioural assertion inside it silently does not exist. Measured: a second run then reported only
the two "the export is missing" failures, and still said nothing about the product. Derive the
population from an artifact that already exists — the test file's own table, a `git ls-files` sweep,
the existing constant — and assert SEPARATELY that the product's new list equals it, in both
directions. That assertion is the one that catches a member added to the gate and nowhere else.

Done this way the pre-fix run is a real measurement: the same file then reported 8 failing
assertions naming the rendered defect for every member of the set, which is the mutant the fix is
checked against. A fix whose red was a crash has no mutant at all.
