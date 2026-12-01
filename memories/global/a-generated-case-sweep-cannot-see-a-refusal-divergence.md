---
name: a-generated-case-sweep-cannot-see-a-refusal-divergence
description: A cross-language equivalence sweep that generates its own cases tests only well-formed inputs, so two ports diverge systematically on every malformed one while it reads green
metadata:
  type: feedback
  scope: global
---

A sweep asserting two implementations agree, whose cases come from a GENERATOR rather than
a hand-written table, tests only the inputs whoever wrote the generator thought of — and a
generator written to exercise a rule writes VALID inputs.
So the two ports can disagree on every malformed input while the sweep reads green, and the
disagreement is SYSTEMATIC rather than incidental: one side validates and refuses, the other
indexes a missing key, reads `undefined`, and answers a real answer of the rule.
That answer is the worst possible one, because it NAMES A REMEDY for a state the rule never
looked at (measured: `checkOutcome({intended:{}, observed:{}})` answered `"block missing"`
where the Python reference refused; an observed side with no count answered `"count
disagrees"`; `detectSiteChange("a","b")` answered `"unchanged"`).

**How to find it.** Build the malformed inputs by hand and run BOTH sides on them, printing
each answer, before writing anything. Expect a fourth shape the ports AGREE on and are both
wrong about — a string where a list belongs counts its characters in both languages.

**How to close it.** Hand-write the refusal rows into a corpus BOTH languages read, in the
suite the task's own command names, not a generator. Then derive which rules have a table
home at all: a hand list of that is a list someone typed, and an `ast` census over the
file's own source found a missing member on its first run. Expect that member to need a
THIRD class rather than a table — a retired requirement has no second language to compare
against — and make each member of that class carry its reason as a string the guard checks,
so the class cannot grow by a rule being quietly dropped into it.

Before writing the validation, read the real PRODUCER of each value rather than its declared
type: a producer returning `null` where the guard tests for `undefined` is the difference
between a guard inert for production and one that refuses every real call.

Related: [[a-mention-is-not-a-property]], [[absence-needs-a-probe-that-could-see-presence]],
[[a-denylist-only-holds-what-someone-typed]], [[plan-assertions-need-reachable-alternatives]].
