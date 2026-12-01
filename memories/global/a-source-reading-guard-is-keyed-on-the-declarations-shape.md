---
name: a-source-reading-guard-is-keyed-on-the-declarations-shape
description: A guard that reads a value OUT of source text matches one line's shape, so moving the declaration makes it read nothing and fail with the wrong message — count every occurrence instead, and control the repair with the second copy's REAL quoting, because a control that misses it reports a blind reader as a proven one
scope: global
metadata:
  type: feedback
---

A guard enforcing "this value is spelled ONCE" usually reads the value out of the declaring file as text, because the file is in another package and cannot be imported.
Its reader is then a regex over one line's SHAPE — `origin: "https://([^"]+)"` — and that shape is not the property.

Move the declaration (hoist it to a named constant above the record, so the record's other member can DERIVE from it rather than repeat the literal) and the reader matches nothing.
The guard fails, but it fails on its own first assertion, with a message about the declaration being gone.
That message sends the reader to the wrong file: the declaration is fine and the READER is what broke.

**Count the occurrences instead of parsing one line.**
"Exactly one absolute address in this file" is the property, it is strictly stronger than reading one property's value, and it cannot be unseated by the declaration moving.

**The control is where this class bites twice.**
Arm the real second copy, not a convenient one.
A path builder spells its copy inside a TEMPLATE literal — backticks — while the declaration is double-quoted, so a reader widened only to double-quoted strings reads `1` with the mutant armed and the control does not fire.
A control that does not fire reads exactly like a repair with nothing left to catch, so the quoting has to come out of the reader entirely: scan for the value's own prefix and stop at any quote.
Measured 2026-11-30 in `your-extension-project`: the first repair passed 10 of 10 with two copies in the file; the second failed 1 of 10 and printed `spells 2 absolute addresses`.

**Expect the widened reader to catch prose.**
Counting every occurrence also counts a dated measurement comment that names the same host for a different reason.
Keep the measurement and name the host by ROLE there, with the reason written beside it; do not widen the guard back to let the comment through, which restores the hole.
