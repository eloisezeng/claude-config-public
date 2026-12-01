---
name: a-rule-that-is-already-true-by-construction-hides-its-defect-upstream
description: A spec rule the pipeline already satisfies makes its own test a tautology; the reachable defect is in the mechanism that satisfies it
metadata:
  type: feedback
scope: global
---

When a task's rule reads as ALREADY TRUE of the running code, do not implement it as written and do
not skip the task. The rule being satisfied is itself a fact about a MECHANISM, and that mechanism
is where the reachable defect is.

Measured 2026-11-23: a spec said "the analyzer judges coverage only inside the practice window", and
it was already true — the detector only ever sees the CUT audio, so no beat outside the window was
reachable at all. A rule written as "filter the beats to the window before judging coverage" would
have been a tautology over a set that already held every input: green for ever, and blind to the one
state that did break coverage. That state was the clamp doing the cutting (`start = max(0.0,
start_sec)`), which the previous task had deliberately left in place and deferred. The honest rule
was therefore about the CUT, not about the beats, and its fixture was a negative cut start.

**Why:** a test of an already-satisfied rule asserts the pipeline's shape, not the product's
behaviour, so it cannot fail and cannot be mutated into failing — the
`[[an-exclusion-set-must-not-include-the-catch-all]]` shape arriving from upstream rather than from
the guard's own set.

**How to apply:** before writing the rule, name the mechanism that makes it true today and ask what
input makes that mechanism wrong. Write the rule over THAT value, say in its docstring why the
literal reading would be a tautology, and expect the previous task's own deferral comment to name
the defect already. Then correct the spec's statement in the SAME commit — see
test whose title asserts the old outcome.
