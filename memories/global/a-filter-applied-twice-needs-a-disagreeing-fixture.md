---
name: a-filter-applied-twice-needs-a-disagreeing-fixture
description: when one rule is spelled at two query/code sites, a fixture that collapses them into one observable leaves the second copy untested and reading green
metadata:
  type: feedback
scope: global
---

When the same rule is applied at TWO sites — a window on an aggregate and again on the query that
resolves which rows the aggregate is about, a predicate in a count and again in a join — a fixture
must make the two copies DISAGREE, or only one of them is ever tested.

**Why:** the natural fixture collapses them. Measured 2026-11-03: a campaign report applied a time
window and a send predicate twice each, and both cases sent every email to ONE person, so
`DISTINCT` made the derived "people reached" read 1 whether the second copy was present or not —
and each case's only assertion read the aggregate's number, which the first copy alone produces.
Two of fourteen mutants survived on that, and both were the test rather than the code. Reading the
tests against the mutants before arming them found a third hole the same way: no case dated a sale
before the window opened, so that bound had nothing behind it at all.

**How to apply:** count the SITES a rule is spelled at before writing the fixture, and give each
one a row that only it can exclude — a second person, on a second name, carrying a second derived
count, so three numbers move rather than one. Then read every case against the mutants you intend
to arm BEFORE arming them; a guard with no case behind it is visible there for free. This is the
same family as `[[a-fixture-helpers-default-pins-the-swept-axis]]` (a held default hides an axis)
and `[[absence-needs-a-probe-that-could-see-presence]]`, one level up: here nothing is held, the
fixture simply cannot distinguish the copies. Preferring ONE site is better still where the shape
allows it — `[[encode-the-invariant-in-the-shape-not-another-guard]]`.
