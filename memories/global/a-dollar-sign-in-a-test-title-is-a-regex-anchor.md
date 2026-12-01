---
name: a-dollar-sign-in-a-test-title-is-a-regex-anchor
description: A `$` in a vitest/jest test title makes it unaddressable by `-t`, so a filtered mutation run selects zero tests, exits 0, and reads as SURVIVED
metadata:
  type: feedback
  scope: global
---

`-t` is a REGEX, not a substring match, so a `$` in a test's own title is an end-of-string anchor and the test becomes unaddressable: `-t 'refuses a feed-priced row at $1'` against a test named exactly that selected **zero** tests.

**Why that is worse than a typo:** a filtered run that executes nothing **exits 0**, so a mutation harness reads it as SURVIVED — a finding about your tests, wearing the costume of a weak test, when the real fault is the filter. The same shape hits any `-t`-driven workflow: a scoped re-run after a fix, a bisect, an affected-test rail.

Money, prices and percentages are exactly where `it.each` titles want a `$`, which is exactly where mutation testing is worth buying, so the two collide by construction.

**Fix the TITLE, not the filter.** Escaping at each call site is one more thing to remember per invocation; renaming to `'... priced at %s USD'` makes every future filter work. The same applies to any other regex metacharacter in a title — `(`, `)`, `[`, `+`, `*`, `?`, `|`.

**How it was caught, which is the reusable half:** `mutate.py`'s fail-closed check classifies a `-t` that selects 0 tests as **MISARMED** rather than SURVIVED. A harness without that check reports the mutant as a test-quality finding and sends you to rewrite a test that was fine. Any tool that runs a FILTERED suite must assert the filter selected something — `[[absence-needs-a-probe-that-could-see-presence]]` — and `[[a-mutant-must-arm-where-the-consumer-reads]]` is the sibling rule for where it arms.

Measured 2026-11-03 in `your-other-project`: five mutants on a buyability classifier, four KILLED and one MISARMED purely on the title's `$`; after renaming, 5/5 KILLED.
