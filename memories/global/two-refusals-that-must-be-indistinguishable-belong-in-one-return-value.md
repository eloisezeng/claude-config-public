---
name: two-refusals-that-must-be-indistinguishable-belong-in-one-return-value
description: When a privacy rule says two outcomes must look alike to a sender, collapse them into ONE return value so the type has no place to put the difference, and assert the two whole answers equal with a non-vacuity control.
metadata:
  type: feedback
scope: global
---

When a rule says two outcomes must be INDISTINGUISHABLE to a sender — "this Template does not
exist" against "it exists and you may not read it", "no such account" against "wrong password" —
a comment saying so is the weakest possible enforcement. The next reader adds the branch, the
diff looks like better diagnostics, and nothing reddens.

**Why:** the distinction is a fact about the TYPE, so put it there. A function whose return type
is `Thing | null` cannot tell its caller which of two nulls it meant; a function returning
`{kind: "absent"} | {kind: "forbidden"}` invites exactly the leak the rule forbids. Collapsing
the two into one value makes the leak a compile-time impossibility rather than a review item
(`[[encode-the-invariant-in-the-shape-not-another-guard]]`).

**How to apply:** give the two cases one return value and say in the docblock that the type is
the enforcement. Then assert the two WHOLE answers equal — not two separate nulls, which is the
assertion that passes while everything else diverges — blanking only the values that must differ
(a chosen identifier, a per-record minted secret), and add a NON-VACUITY control: a third input
that should answer differently must answer differently under the same blanking, or the blanking
is what made them equal. Arm a mutant that makes one of the two cases LOUDER (a throw, an extra
field) rather than one that deletes a check; that is the mutant the rule exists to forbid.

Also weigh whether the silence protects an honest flow, and name the lane that would end it:
measured 2026-11-30, a silent drop for an unreadable origin was also the only answer an honest
fork of an unlisted item could get, because the client held no link to prove it could read one.
When that gap closes, the decision is revisable, so the dependency belongs in the OTHER lane's
file (`[[closing-a-lane-can-retire-an-open-decision]]`).
