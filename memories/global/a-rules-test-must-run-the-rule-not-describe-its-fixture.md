---
name: a-rules-test-must-run-the-rule-not-describe-its-fixture
description: A case asserting facts about its own literal fixture is a tautology, not a reproduction; extracting the predicate is not the fix — the rule's parameter must be named once
metadata:
  type: feedback
scope: global
---

A test that claims to reproduce a finding about a RULE must run the rule over its fixture, not
assert facts about the fixture. A case built as `expect(aliased).not.toContain('f(')` plus
`expect(aliased).toContain('f')` is a tautology of how that literal was typed: it is green for any
rule, including the defeated one it was written to retire, so the mutant reverting the rule SURVIVES
while the round records that case as its executable reproduction.

**Extracting the predicate into a pure function is NOT the fix.** Once the matcher is callable, the
case can drive it — and still goes green when the rule is reverted, because the rule's call site and
the case each carry their own copy of the rule's PARAMETER. The fix is to name that parameter
exactly ONCE and have both read it, so the rule and the case proving the rule cannot disagree;
reverting it then reddens the case instead of passing quietly. Keep the retired value as its own
literal, never derived from the live one, because it is a historical fact about what the guard used
to count rather than a value derived from what it counts now.

**Why:** a surviving mutant whose subject is a TEST is usually read as "the test is weak somewhere",
which invites strengthening the assertion. The defect is narrower and mechanical: the assertion
never reaches the rule, because the rule's identity lives in two places. Ask of any such case
"which single value would I have to change to make this case lie?" — if the answer is a literal the
case does not read, the case cannot see a revert.

**Measured 2026-11-22** (your-other-project, PR #638): a census guard counting an exported identifier
across production files. Round 2's arm reverting the needle to the retired call text SURVIVED, and
the round recorded the aliasing case as its reproduction. Round 3's lens caught it at confidence
0.99. After extraction alone the arm still survived; after the needle was named once and both sites
read it, the same arm was KILLED by exactly that case, alongside a positive control killed by three
cases and a negative control correctly MISARMED.

Related: [[a-mention-is-not-a-property]] · [[a-guard-that-predicts-a-writer-must-be-that-writer-run-dry]] ·
[[a-surviving-mutant-may-mean-the-property-is-unobservable]] · [[eval-clauses-are-code-not-prose]] ·
