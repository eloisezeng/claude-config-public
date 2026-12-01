---
name: a-layer-with-the-same-effect-may-not-establish-the-property
description: Two mitigation layers described as equivalent coverage can reach the same EFFECT by different mechanisms, so an assertion about the mechanism fails in the layers the prose calls already covered — assert the property in every layer before writing the prose
metadata:
  type: feedback
scope: global
---

When several layers are described as covering one risk between them, the description is almost
always about the EFFECT, while the test you are about to write is about the MECHANISM. Those come
apart: a layer can deliver the effect without establishing the property, so the new assertion
fails in the layers the prose names as already safe, not only in the gap it was written for.

**Why:** the coverage sentence is written by whoever added each layer, in that layer's own
vocabulary. "Chromium takes `--mute-audio` and firefox `media.volume_scale` at LAUNCH, so every
context those two engines make is quiet; webkit has no such flag" is true about audibility and
silent about the constructor. The test that proves the fix asserts
`typeof AudioContext === 'undefined'`, and measured 2026-11-20, a fixture page read `'function'`
in ALL THREE engines — so a brief that predicted a webkit-only red was describing the effect while
the assertion measured the property. The same shape recurs wherever a mitigation has a cheap
ambient form and an exact one: a muted output beside a deleted capability, `display: none` beside
an unmounted node, a disabled limiter beside a raised quota, a filtered log beside a redacted
field.

**How to apply:** write the assertion about the PROPERTY first, then run it in every layer the
prose says is already covered, before you write a line of the fix or repeat the prose. Read each
layer's claim as a claim about its own mechanism and never as the property's transitive closure,
and when the measurement disagrees with the inherited sentence, fix the sentence in the SAME change
— every stale "this engine is already covered" comment is the next session's wrong prediction. An
inherited per-layer claim is a PREDICTION about an assertion that did not exist yet, so it is
`[[an-inherited-environment-fact-is-a-stale-measurement]]` with a mechanism attached, and the
belt-and-braces layer that survives is a belt: say so where it is configured, so nobody later reads
it as the thing that makes the property true.
