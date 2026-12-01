---
name: a-fan-outs-file-ownership-constrains-the-design
description: In a parallel fan-out, "do not edit another seat's files" also decides which designs are available, so a decision taken under it must record that the constraint, not the merits, closed the alternative
scope: global
metadata:
  type: feedback
---

A fan-out brief's ownership rule ("each session owns ONE file group and must not edit files owned by another group") reads as a coordination rule and acts as a DESIGN rule.
The better answer to a seat's own item routinely lives one import away, in a file a live sibling owns, and the seat then picks the answer its ownership permits — which is a legitimate choice and an illegible one, because the artifact records only the choice.

**Why:** a later reader cannot tell "we weighed this and maximising is right" from "the right fix spanned three seats, so it was not available".
The second is revisitable the moment one session owns all three files; the first is settled.
A decision that does not say which it is gets re-litigated by the next review round, or worse, stands forever as though it had been decided on the merits.

**How to apply:** when a constraint rather than a judgement closes the alternative, say so where the decision lives, and name the exact file set a single owner would need.
Measured 2026-11-30 in your-extension-project wave 2: closing a tiled pane kept maximising the owner's window instead of restoring its prior size, and three of the five recorded reasons were about the merits while two were that `PaneRecord` lives in `extension/src/lib/contracts/` (group 6, live) and the close's shape in `extension/src/blocks/beside.ts` (group 13, live).
The lane therefore closed with the decision AND the one-session file set, so it can be reopened as a decision rather than rediscovered as a defect.

Separately, prefer giving such a decision a NAMED VALUE a test pins over a sentence in a comment: `OwnerRestore` carrying `state: "maximized"` is killed by a mutant, and the comment it replaced was not.
See [[extracting-a-seam-leaves-its-real-implementation-untested]] for what the extraction does not buy, and [[parallelize-a-ranked-backlog-by-disjoint-file-groups]] for the split this constraint comes from.
