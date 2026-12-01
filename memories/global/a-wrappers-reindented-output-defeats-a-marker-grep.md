---
name: a-wrappers-reindented-output-defeats-a-marker-grep
description: A wrapper that re-indents or re-prefixes its subject's output makes an anchored marker grep match nothing, so a correct verdict reads as a verdict with no evidence behind it.
metadata:
  type: feedback
scope: global
---

A harness that runs a subject and then prints the subject's own lines usually REWRITES their
prefix — `sed 's/^/  /'` to indent them under its verdict, a log prefix, a bullet. An anchored grep
for the subject's marker (`grep '^FAIL'`, `^PASS`, `^ERROR`) therefore matches nothing, while the
wrapper's own verdict line matches fine.

**Why:** the result is the most misleading shape available. The verdict says `KILLED` and the
evidence count says zero, which is byte-identical to the genuinely dangerous case — a red with no
failing assertion, which means a worker died and a file never ran
(`[[a-red-suite-with-no-failing-test-lost-a-worker]]`). Measured 2026-11-26: two mutants both
reported `KILLED` with `grep '^FAIL'` returning nothing, and re-running them cost two three-minute
browser runs to discover the harness had been printing `  FAIL  ...` and `  FAIL lines: N` all
along, two spaces in. The refutation was already inside my own captured output
(`[[a-control-must-match-the-probes-shape]]`).

**How to apply:** grep the WRAPPER's rendering, not the subject's — read the wrapper's print
statements once and anchor on what it actually emits, or match unanchored and accept the noise.
Where a wrapper prints a verdict AND an evidence count, require the count to be non-zero before
believing the verdict, so a kill with no named assertion fails loudly instead of reading as a pass.
This is the prefix-rewriting member of the same family as
`[[a-progress-filter-matches-the-subjects-own-vocabulary]]` and
`[[enumerate-the-transforms-between-authoring-and-use]]`: the artifact that is GREPPED is not the
one the subject WROTE.
