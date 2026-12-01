---
name: a-test-name-filter-is-a-regex
description: vitest/jest `-t` is a REGEX, so a test name containing () [] + ? silently matches nothing and the run exits 0 — a filtered check that cannot fail
metadata:
  type: reference
  scope: global
---

`vitest -t <pattern>` and `jest -t` treat the pattern as a REGULAR EXPRESSION, not a substring.
A test title containing regex metacharacters therefore cannot be selected by quoting it verbatim.

Measured 2026-11-02: the filter `with lower() only` against the title
"folds the address with lower() only, so a case difference is the same person" matched NOTHING,
because `()` is an empty capture group and the pattern reduces to `with lower only`.
The run printed `Tests  18 skipped (18)` and **exited 0**, which on every mechanical signal is
indistinguishable from a passing run — so in a mutation battery it reads as a SURVIVING mutant and
in CI it reads as a green check over nothing.

**How to use this.** Keep every `-t` filter free of metacharacters: pick a sub-phrase of the title
that has none, rather than escaping. And never judge a filtered run by its exit code alone — assert
that a test actually PASSED or FAILED, because "no test ran" is the fail-open this flag invites.
The rule that catches it is a positive control: ask for a name matching nothing and require the
harness to report that case distinctly, not as a pass.
See [[a-guard-must-be-satisfiable-not-just-failable]] and
[[absence-needs-a-probe-that-could-see-presence]].

A CHARACTER CLASS IS THE QUIETEST FORM OF THIS. Measured 2026-11-23: a mutant's filter was the test's own title, `sends domainlist[0] to the DomainStatus endpoint, and no domainentry key at all`, and `[0]` is a character class matching the single digit `0`, so the pattern needed the literal text `domainlist0` and selected ZERO tests. A bracketed index is normal in a test title that names an API parameter, and nothing about the title looks like a pattern. Pick a filter substring that carries no metacharacter, or escape it; a harness that reports MISARMED on a zero-selection filter is the only reason this did not read as a green run.
