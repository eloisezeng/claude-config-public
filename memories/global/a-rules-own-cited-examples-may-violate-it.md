---
name: a-rules-own-cited-examples-may-violate-it
description: A recorded rule that names its own precedents may be contradicted by them, so check the precedents against the rule before obeying either
metadata:
  type: feedback
scope: global
---

A rule written down with its own precedents beside it ("X has licensed two so far, A and B") reads as a rule PLUS its evidence, and a reviewer quoting it quotes both halves as one fact.
Check the precedents against the rule before you obey either, because the cheapest way for a rule to go stale is for the practice to drift while somebody keeps appending the drift to the rule's own example list.

**Why:** measured 2026-11-30 in your-extension-project. `scripts/wire.py`'s header says "A call is ADDED only where section 47 of `docs/specification.md` names a fact that needs one ... section 47 has licensed two so far, `deliver` (R-484) and `delete` (R-381)."
Section 47 of that specification lists R-273, R-274, R-275, R-276, R-277 and R-285.
Neither R-484 nor R-381 is in it.
So the header's rule and the header's own two examples contradict each other, and both were quoted at me — by two independent review lenses at `high` — as one settled contract.

**How to apply:** when a finding cites a recorded rule, resolve the rule's own named examples against it in the same read (`grep` the section, list its members, check each example is a member).
Three outcomes, and they take different actions:

- The examples satisfy the rule. Obey it.
- The examples violate it, and the rule is what everyone believes. Say so in writing, and prefer a design that needs no exception at all — the departure being twice-practised is NOT a licence to depart a third time, it is evidence the rule is unsettled and the decision is the owner's.
- The rule is unreachable for your input class. That is `intentional`, not `the reviewer was wrong`; name the class and quote the decision, per [[a-paraphrased-facts-block-entry-can-invert-its-decision]].

In the measured case the third route was the right one: reusing the existing call under the rule's own sanctioned CHANGE shape ("a key whose absent value is spelled `null`") dissolved the licence question entirely, needed no amendment, and halved the round trips.
Reaching for the rule's precedent as cover would have shipped a third unlicensed call and left the contradiction for the next reader.
Related: [[a-codebase-may-have-rejected-your-fix-in-writing]], [[a-declared-branch-rule-may-enforce-nothing]].
