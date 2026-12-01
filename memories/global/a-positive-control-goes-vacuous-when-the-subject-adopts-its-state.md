---
name: a-positive-control-goes-vacuous-when-the-subject-adopts-its-state
description: When a change moves a value's MEANING without changing its type, rename the constant that stated the old meaning and re-derive every positive control, because a control is satisfied by the subject the moment the subject adopts the state the control existed to distinguish
metadata:
  type: feedback
  scope: global
---

A change can move what a value MEANS while leaving its type and often its number alone, and nothing
in a compiler, a linter or a test run can see that.
Two things then rot together, and both read green.

**The constant's NAME becomes a true-looking lie.**
One test file held `FIRST_COUNT_ONE = 24.92`, a time that stopped being the thing the name says
while remaining a perfectly real time in the same grid.
Its two use sites were "one step forward of the block under test" and "just past that block's own
end"; neither was a claim about the named property any more, and a reader arriving later would take
the name as a verified fact about the product.
RENAME it rather than retyping it, re-commenting it or leaving it: the rename is the census, because
it makes every use site state which fact it is relying on, and a use that cannot be restated in the
new vocabulary is a finding.

**The positive control is satisfied BY the subject.**
That same file asserted a sequence of rendered digits and then, as its control, stepped one block
forward and required a different digit — the point being that every assertion above it would also
pass for a readout frozen on one block.
The change put that control's own digit onto the block under test, so the control became an
assertion the subject satisfies for free: still green, discriminating nothing.
Ask of every control "which two states does this separate?" and re-derive it in the new world; here
it had to invert, from *the readout can show this digit at all* to *the readout can show a DIFFERENT
digit at a different time*.

Measured: an arc's last fix round faced 25 browser-level failures across 7 spec files, all on one
expectation shape.
Thirteen fell to a single edit, because the number behind them lived in ONE measured helper table
rather than at thirteen call sites (`{47, 24, 13}` -> `{47, 34, 22}`), which is
The remaining twelve were restatements of exactly this kind, and ZERO lines of production code
changed in that round — which is the tell that the failures were about what the tests CLAIMED, not
apart by reading what the test claims before touching either side).
State each restated expectation with the value the old code read beside the new one, so the diff
type-shaped sibling of the rename rule and [[a-guard-must-be-satisfiable-not-just-failable]] for
the other way a green assertion can be empty.
