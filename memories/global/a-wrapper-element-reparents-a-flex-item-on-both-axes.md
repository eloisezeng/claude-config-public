---
name: a-wrapper-element-reparents-a-flex-item-on-both-axes
description: A wrapper div makes its children flex items of IT, not of the container the reference drawing stretches them across, so the structure is part of what a port copies; deleting the wrapper fixes the cross axis and introduces a MAIN-axis defect in the same move, because the same `flex-shrink: 1` that was inert inside the wrapper now shrinks the child
scope: global
metadata:
  type: feedback
---

When a reference drawing stretches a control across a panel and the built version draws it short, the cause is often not a missing width rule.
**A wrapper element re-parents its children: they become flex items of the WRAPPER, and every flex rule of the container the drawing meant for them applies to the wrapper instead.**
A comparison that reads values and not structure cannot see this; `display` is the tell, because a flex item's `inline-flex` computes to `flex` and a non-item's does not.

So treat the reference's STRUCTURE as part of what is being ported.
Where the drawing makes three parts siblings inside one container, return them as a list and spread them at the call site rather than wrapping them for tidiness — and say in a comment that the parent is the flex container the drawing stretches them across, because the next reader's instinct is to wrap them again.

**Then expect a second defect in the same move, on the other axis.**
Inside the wrapper the child's default `flex-shrink: 1` had nothing to shrink against; as a direct child of a scrolling column container whose content overflows, the same declaration takes height off it.
Fix that with `flex: none` on the part alone, which leaves the cross-axis stretch — the thing the move was for — untouched, and record the measured pair of numbers beside the rule.

Measured 2026-11-30, your-extension-project's panel: `needsYouBlock` wrapped its label, warning and button in a `div`, so the button drew 63.53px wide against the mockup's 339px and reported `display: inline-flex` where the mockup reported `flex`.
Flattening it to `needsYouParts` fixed the width and produced a NEW divergence, `height: 30.11` against 34, which `.sbody [data-part=fix-it] { flex: none; }` closed; a mutant restoring `flex: auto` reddens on that height alone.
