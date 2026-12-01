---
name: moving-a-caller-onto-a-shared-producer-inherits-its-constants
description: Reusing a shared producer rather than copying it is right, and it silently hands the new caller every constant the producer had hard-coded for the old one — make the differing one a REQUIRED field
metadata:
  type: feedback
  scope: global
---

"Reuse the one producer, never a copy" is the right instruction, and it is a claim about the DECISION the producer makes, not about the constants it happens to hold.
A producer written for one caller has that caller's choices baked in as literals — which vendor command to send, which channel to charge, which retry budget, which clock.
The moment a second caller is routed through it, every one of those literals becomes the new caller's too, silently, and the diff shows only a function call where a parameter used to be a hard-coded line.

So before moving a caller onto a shared producer, list the producer's literals and ask of EACH one whether it is true of the new caller.
Where one differs, it becomes a REQUIRED field on the producer's input — never a defaulted one, because a default is the old caller's answer reinstated in a place nobody will read again.
A required field makes the compiler enumerate every existing call site in the same commit, which is the only census that cannot be skipped.

**Why:** measured 2026-11-20 on two money executors sharing one rail producer.
The shared producer sent `connector.purchase(req)` on its primary vendor's rail; the second lane routed through it has always sent `connector.register(req)` to that same vendor.
Reusing the producer as it stood moved a live money path onto the other lane's vendor command.
Nothing in the design review saw it, nothing in the type system saw it, and the new lane's own five tests all passed — it surfaced only as five unrelated suites reddening on the first green run (`expected 'owned' to be 'candidate'`), which is luck rather than a mechanism.
The fix was `command: 'purchase' | 'register'` as a required member of the rail choice, so each lane names its own and neither can move by default.

