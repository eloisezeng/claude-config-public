---
name: a-substring-rewrite-can-redirect-a-mutant-to-the-original
description: mutate.py's --rewrite/--src-rewrite are plain substring replacements, so a sibling whose module name is a PREFIX of the module under test silently points the test copy back at the unmutated original and every mutant reads SURVIVED
metadata:
  type: feedback
  scope: global
---

`mutate.py`'s `--rewrite FROM=TO` and `--src-rewrite FROM=TO` are plain substring replacements over the copied file's text, applied in the order given.
So a sibling import whose module name is a PREFIX of the module under test rewrites the module under test too: with `--rewrite './appraiserComparison=../appraiserComparison'`, the test copy's own `from './appraiserComparisonData'` becomes `from '../appraiserComparisonData'`, which is the TRACKED, UNMUTATED file.
The copy then runs the real module, so every mutant comes back SURVIVED while the harness reports `tracked files unchanged: True` and a clean baseline — the fail-open wears the costume of a finding about your tests.

The tell is the shape of the result, not any error: several unrelated mutants all SURVIVED, each with exactly `1 passed | N skipped`, means the named test RAN and PASSED, so the mutant never reached the consumer (`[[a-mutant-must-arm-where-the-consumer-reads]]`).

**Bound every rewrite with the import's closing quote** — `"./appraiserComparison'=../appraiserComparison'"` — which makes each pattern match a whole module specifier and nothing else.
Measured 2026-11-03: three mutants in one batch went 0/3 SURVIVED under bare patterns and 3/3 KILLED by their named tests under quote-bounded ones, with no other change.

Same family as `[[a-dollar-sign-in-a-test-title-is-a-regex-anchor]]`: a mutation harness's own addressing is a transform between what you wrote and what ran, and it must be checked at the point of use (`[[enumerate-the-transforms-between-authoring-and-use]]`).
