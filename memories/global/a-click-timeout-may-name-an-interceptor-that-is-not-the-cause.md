---
name: a-click-timeout-may-name-an-interceptor-that-is-not-the-cause
description: A browser click that times out names whatever element the hit test found, which is a bystander when the real cause is that the target sits outside a clipping ancestor — so measure the target's box against that ancestor's before touching the locator, and fix the page
metadata:
  type: feedback
  scope: global
---

When a browser-driven click times out, the runner names the element its hit test landed on and calls it the interceptor.
That element is a BYSTANDER whenever the real cause is that the target was painted outside an ancestor with `overflow: hidden`: the clip removes the target's pixels, the hit test falls through to whatever sits behind, and the error names a section, a scrim or a sibling that did nothing.

**Why:** the error's vocabulary points at the wrong party, so the obvious next move is to adjust the locator, add a wait, force the click or scroll the target into view — all of which are repairs to the TEST for a defect in the PAGE.
A clipped control is unreachable by a real person too, so a test that is made to pass over it hides a product defect behind a green assertion.
Measured 2026-11-27 on a mockup: a click on a switch inside a popover timed out with `<section id="step-two">` named as intercepting pointer events, and the measurement was `{"vidTop":306,"vidH":290,"popTop":107,"popH":408,"overflowTop":198}` — a 408px popover anchored inside a 290px video box that clips its own overflow, so 198px of it, including every switch, existed in the DOM and was painted nowhere.
No anchor inside that box could have shown it whole.

**How to apply:** before editing the locator, print the target's `getBoundingClientRect()` and the rect of each ancestor whose computed `overflow` is not `visible`, and compare them.
An overflow larger than zero is the answer, and the number is the argument for the page change.
Fix the page: move the overlay into a non-clipping wrapper outside the clipping element, which is usually one `position: relative` div plus an anchor change, rather than relaxing the clip, which changes how everything else in that element paints.
Then pin the class with an assertion that hit-tests the overlay's OWN top and middle points back to the overlay, because an assertion that merely finds the element in the DOM passes for a fully clipped one.
A geometry probe is also the honest way to tell this apart from a genuine interception, where the named element really does cover the target and its rect contains the target's centre.

