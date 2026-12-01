---
name: a-fixture-in-a-rules-degenerate-shape-hides-the-rules-absence
description: "A fixture carrying the ONE value for which a rule asks nothing (`[]`, `scope: \"any\"`, no limit, every feature on) makes the rule's total absence from the product invisible — restrict the fixture and read whether ANY test answer moves, because no answer moving IS the finding; then expect enforcing it to redden every world that re-keys its own fixtures, since a re-key helper covers the field it was written for and not the one naming which subjects a document may act on"
metadata:
  node_type: memory
  scope: global
  type: feedback
  modified: 2026-11-28T00:00:00.000Z
---

A rule restricting a document to what it declares — the sites it may run on, the destinations it
may send to, a spending ceiling, an allowed-origin list — has a DEGENERATE input for which it
asks nothing: the empty list, `scope: "any"`, a null limit. A fixture built in that shape is
accepted by the validator, reads as a complete document, and is satisfied identically by a
runtime that enforces the rule and by one that has never heard of it. Nothing in the diff, the
typecheck, the coverage report or a review round distinguishes the two, because the fixture
never reaches the branch.

**The detection is a measurement, and its result is counter-intuitive.** Restrict the fixture
to a real value, give it the smallest non-degenerate shape the rule can disagree with itself
over, and run the suite. If NO test answer moves, that is the finding: not "the change is
safe", but "no code reads this field". Measured 2026-11-28 in your-extension-project: restricting the shared
Template fixture to one site and giving it two destinations under two different features changed
no answer in all 414 unit tests, and the field turned out to be read in three places, all of
them inside the validator and none in the browser. A Template declaring one domain was offered,
applied, and sent an item's words from any site whose content test passed.

Two destinations under two DIFFERENT features is the smallest fixture for a per-item switch
rule: one feature on and the other off must allow one and refuse the other, which a single
destination cannot show and an empty list cannot show at all.

**Enforcing the rule then reddens the test worlds, and that red is the same defect one level
up.** A browser or integration world that re-keys the fixtures onto its own site has a helper
for exactly that (`here(document) => ({ ...document, site: SITE })`), and such a helper covers
the field it was written for. The field naming which sites the document may ACT on is a second
field with a different name and usually a different shape, so the world moves every document's
site except that one. Six browser specs failed on exactly that, which reads as a regression and
is a fixture gap. Give the helper a sibling that re-keys the declaration (`runsHere`), and make
it leave the degenerate shape alone so any spec exercising the unrestricted half still does.

**How to apply:**
- At any fixture carrying `[]`, `"any"`, `null` or every-switch-on for a field a rule reads, ask
  what the rule asks of that value. If the answer is "nothing", the fixture cannot test the rule.
- Restrict it, run the suite, and read a zero-change result as the finding. Say the number.
- Put the predicate in ONE function the validator and the runtime both import, so the answer the
  validator would give and the answer the product acts on cannot diverge.
- Expect the enforcement to redden the e2e worlds. Fix the world's re-keying, not the rule.
- Mutate the unfiltered reader and the always-true predicate, and attribute each kill to named
  tests — one of my own new tests was vacuous and the mutant found it, not a review pass.
