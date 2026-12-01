---
name: two-layers-that-both-deliver-a-refusal-need-a-probe-per-layer
description: Where two independent layers each deliver the same refusal in full, every test driving a real control is killed only by deleting BOTH, so each single-layer deletion reads green everywhere — pin each layer with its own probe that removes the others deliberately
metadata:
  type: feedback
scope: global
---

A refusal delivered by two independent layers is, from any real control's point of view, one
refusal. Every control the product draws sits behind both, so a case pressing one and asserting
the refusal is killed only by the mutant that deletes BOTH. Each single-layer deletion leaves
that case green, and the layer is then free to be removed by a seat who sees no red anywhere.
The composite case is correct and it is not a pin.

**Why:** the two layers were usually added at different times for different reasons and read as
belt and braces, so nobody ever asks which of them a given test is about. Measured 2026-11-29 in
a browser extension: a synthetic `.click()` on a control is refused twice, once by
`refuseUntrusted(root)` cancelling the event at the closed shadow root in the capture phase and
again by `onTrusted`'s own `isTrusted` test at the listener. Deleting the first left the offer's
press case GREEN; deleting the second left it GREEN; deleting both reddened it, `1 failed`, one
named assertion. The project's text guard did not close the gap either — its regex for
`if (event.isTrusted) handler(event)` was unanchored and the file carried that line TWICE, in
`onTrusted` and in `onTrustedCapture`, so deleting either copy still matched, which is
`[[a-mention-is-not-a-property]]` wearing a second costume.

**How to apply:** count the layers before you write the case, by reading what the control's host
and its listener each do, not by reading the prose. Then build ONE PROBE PER LAYER in which the
other layers are deliberately absent — here, a button bound through the guarded listener with no
shadow root above it at all, and a plainly bound button inside a real closed root — so each
probe's silence names its own layer and each single-layer mutant has exactly one killer. Press
every probe for real afterwards and require exactly one run: a probe nobody can press is silent
too, so the real press is the non-vacuity control for the half above it. Keep the composite case
as well, because it is the only one about the surface the product actually ships. Where two
layers genuinely overlap, say in each layer's own file which one is the belt, so the next reader
does not take the survivor for the thing that makes the property true —
`[[a-layer-with-the-same-effect-may-not-establish-the-property]]`.
