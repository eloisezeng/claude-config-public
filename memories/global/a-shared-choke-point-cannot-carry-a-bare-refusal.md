---
name: a-shared-choke-point-cannot-carry-a-bare-refusal
description: "Add the gate at the one choke point" decides LOCATION and silently also decides SHAPE — count the choke point's callers and classify each by whether the new refusal is TRUE of it
metadata:
  type: feedback
  scope: global
---

"Put the gate at the one choke point so no route can bypass it" is the right instruction about WHERE, and it says nothing about SHAPE.
A choke point worth gating is reached by many callers, and its existing refusal value already carries ONE meaning that every caller reads.
Adding a second meaning to that one value makes the gate correct and the CALLERS liars: the sites that are not the gated action keep reporting the old reason for the new refusal, in their audit rows and in what they hand back up.

So before adding the refusal, count the choke point's call sites and classify each by whether the new refusal is TRUE of it.
Then widen the result to a DISCRIMINATED refusal and **rename the producer**, because the rename is what enumerates every caller in the compiler — retyping in place leaves every `if (!x.ok)` compiling and reading one branch for both meanings, which is the same fail-open the choke point was supposed to close.
Each site then declares what the new refusal does there, and the new refusal gets its OWN audit type.

Order matters inside the choke point too: a check that needs an authoritative subject runs AFTER the check that establishes which subject is authoritative.

**Why:** measured 2026-11-04 on a money executor. A handoff said to add a hyphen refusal at `buyItemIdentity`, "the buy path's one choke point, which covers `buy_domain` and `hand_register`".
It is called from **11 sites**, and it also covers `place_backorder` and a circuit-breaker tail — and that tail reports every `{ok:false}` item to its caller as `mismatched` and audits `buy_item_identity_mismatch`.
A hyphenated name is neither mismatched nor an identity problem, so a bare refusal there would have written two false statements per refused name while the gate itself read correct.

