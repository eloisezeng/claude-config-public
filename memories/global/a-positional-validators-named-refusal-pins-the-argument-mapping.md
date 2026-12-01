---
name: a-positional-validators-named-refusal-pins-the-argument-mapping
description: a swap between two same-typed positional arguments whose branches return the same answer is invisible to every output test, and the validator's own per-parameter refusal message is the channel that covers it
metadata:
  type: feedback
scope: global
---

A call that maps NAMED fields onto SAME-TYPED POSITIONAL arguments — a record of nine facts handed
to `rule(a, b, c, …)` taking six booleans in a row — can have any two of them swapped with no type
error, and the swap is often invisible to every test that reads the ANSWER.
It is invisible by construction wherever the swapped pair are ADJACENT branches returning the same
value: three early refusals that all answer `none` mean no input exists for which exchanging two of
them moves the output, so the end-to-end spec, the unit table and the mutation battery are all
structurally blind to that class, and the coverage row reads as if it covered the mapping.

**What covers it is the refusal, not the answer.** A rule that validates every argument BEFORE it
branches and NAMES the parameter in each refusal (`flag("panelOpen", …)` throwing `panelOpen is not
a yes or a no`) exposes a second channel that separates every position: hand ONE field a value
outside its own vocabulary, and read which NAME comes back.
Write one row per field, cast deliberately at the boundary the types forbid — the cast is the point,
because a typed call cannot reach the validator — assert the row list EQUAL to the record's own
keys so a tenth field with no row reddens, and put a positive control beside them proving a wholly
valid record passes through unrefused, so each refusal is attributable to the one field its row
changed rather than to the record's shape.

Before reaching for this, ask which swaps the output genuinely CAN separate and name the rest in
the file: a boolean landing in a count's position is already observable because the count's
validator refuses it, and two counts whose branches answer different words separate themselves.
The technique is for the pairs that are left.
Where the rule exports no vocabulary constant and belongs to another owner, build the expected set
as `Record<TheUnion, true>` rather than a hand-typed list, so a new member of the union leaves a
required property missing and the file stops building —
`[[a-guard-must-be-satisfiable-not-just-failable]]`, `[[plan-assertions-need-reachable-alternatives]]`,
`[[a-fixture-helpers-default-pins-the-swept-axis]]`.
