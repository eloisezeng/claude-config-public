---
name: a-throwing-validator-makes-every-refusal-case-vacuous
description: "a validator that THROWS on a malformed fact set satisfies every 'the subject refused' case, so a renamed field reddens only the positive cases and reads as a broken feature"
metadata:
  type: feedback
  scope: global
---

A validator that refuses a malformed input by **throwing**, rather than by returning one of
its own refusal values, makes every test case whose expectation is "the subject refused"
satisfiable by that throw. The case asserts `saved === false`, the throw produces exactly
that, and the case passes while never reaching the rule at all.

So when a fact is renamed and a fixture goes stale, the failure is **asymmetric**: the
negative cases stay green and only the cases that need the input to PASS go red. That shape
reads as "the feature broke" and sends the next reader into the handler, when the whole
cause is one key in a fixture.

Measured 2026-11-30 in your-extension-project. `shared/src/rules.ts`'s `checkTemplate` requires its argument to
name exactly `CHECK_TEMPLATE_KEYS` and otherwise throws `RangeError`. An earlier task had
renamed R-310's `features` list of names to `features_with_services`, carrying each feature's
own facts, because two new per-feature refusals made the rule read those facts rather than the
name. One package's unit case was renamed with it; another's fixture was not. Of the four
affected cases in `plugin/test/template-commands.test.ts`, the one built on *a Template the
rule refuses* passed — on the throw — and three went red. `node --test` exit 1, four cases,
one key.

**Guard a nested fact set at EVERY level.** That file already measured its fixture's outer key
set against the rule's own `CHECK_TEMPLATE_KEYS` constant, and that guard did redden by name,
which is the only reason the cause was one read away. Nothing measured the INNER keys, so
renaming one of a feature's own facts would have reddened nothing in that package. Add the
sibling guard against the inner constant, with its negative side asserted in the same block
(a fact set missing one key must be refused), or the guard can pass by accepting anything.

**A package in no group's ownership and in no gate's step list carries its red for as long as
nobody runs it.** This red was on the default branch, predated the branch that found it, and
no commit in the 22 since its base touched that package. What found it was a different tool —
a mutation battery that runs that package's suite as part of its own positive control and
refuses to arm anything while the control fails. Check what the gate's step list actually
covers before believing a green arc covers a package.

**Why:** the asymmetry is the trap. A renamed field looks like a broken feature, and the
reader who starts at the red assertion debugs a handler that did nothing wrong.

**How to apply:** when a positive case reddens and its negative twin stays green, suspect the
FIXTURE before the subject, and ask whether the validator's refusal is a value or a throw.
Prefer a validator that returns its refusal, so a malformed input is a distinguishable answer
rather than an outcome shared with every legitimate refusal. Related:
[[moving-an-answer-to-a-new-field-leaves-the-old-guards-reading-unanswered]],
[[a-shipped-artifact-is-the-suites-fixture-base]],
[[a-fixture-satisfying-both-clauses-pins-neither]],
[[a-test-fixture-may-not-invent-a-payloads-field-names]],
[[replacing-a-list-with-a-glob-changes-the-set]].
