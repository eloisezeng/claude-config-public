---
name: a-new-class-name-inherits-an-existing-global-rule
description: In a single-file page with one global stylesheet, a new component's class name silently inherits any existing rule of the same name, so census your new names against the file's whole selector set before styling
scope: global
metadata:
  type: feedback
---

A new component's class name in a page with ONE global stylesheet is not a fresh name: the cascade applies every existing rule of that spelling, so the component renders with a stranger's background, border, position or font and NOTHING names the cause — no error, no failing selector, and the rendered-tree assertions all pass because the tree is the one you wrote.
The defect is visible only by eye, and it reads as a styling mistake in the new code rather than as a collision.

Measured on `design/mockups/index.html` (2026-11-28): naming a saved chat's title row `top` picked up the document's own sticky-header rule (`position:sticky;background:var(--paper);border-bottom:1px solid var(--rule)`), which painted a grey band and a horizontal rule behind every one of the five chat titles.

**Why:** the fix for the instance is one rename, and the fix for the CLASS is a census — so take the census, because the next collision is the one you cannot see.

**How to apply:** before styling a new block in such a file, intersect your new class names against every selector the file already defines, and classify each hit as deliberate reuse or a collision to rename.
Compute it rather than eyeballing it: in the measured case the intersection held 13 names, 12 of which (`acts`, `cpill`, `dish`, `fbar`, `icons`, `label`, `on`, `quiet`, `rest-cart`, `side`, `small`, `title`) were the file's own components reused on purpose, and exactly one was the defect.
A one-screenshot check finds the instance; only the count tells you the rest are safe.
