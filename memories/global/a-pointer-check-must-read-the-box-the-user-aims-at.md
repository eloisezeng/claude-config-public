---
name: a-pointer-check-must-read-the-box-the-user-aims-at
description: A browser check that enters the interaction region before measuring its target reads a layout the user never aimed at, so it passes on a control no real pointer can hit
metadata:
  type: feedback
scope: global
---

A pointer check that moves into the interaction region and THEN reads its target's box measures a layout no user ever aims at, so it passes on a control a real mouse cannot hit.
The arrival is itself the event that moves the target: a hover-revealed toolbar, a sticky header that appears on scroll, an input that grows on focus, a tooltip that reflows the row.
Read the box in the state the user aims FROM (pointer parked outside, the reveal settled into its resting state), move to that box, and require the effect without moving again and without waiting out the state's own timeout.
Three readings make the pass non-vacuous: the DISPLACEMENT between the box read and the box painted (zero means the check never left the easy order), the ELAPSED time against a budget shorter than the reveal's auto-hide, and the mechanism's own witness — a CSS `:hover` reading false proves the paint came from somewhere else.
Sweep the mirror image too, because a reveal that appears under the pointer also DISAPPEARS under a pointer that never moved.

Fix it in the product by deciding from the pointer's position over the band of rows the target can occupy in EITHER state, as a pure function, rather than from the target's own five-pixel box; the band being one absolute interval in both states is the invariant the bug violates, and a property test sweeping both states and requiring identical answer sequences pins it.
Prove the rewritten check by arming the old behaviour in a COPY of the loaded directory and requiring a non-zero exit whose failure names that check, hashing the tracked tree either side — a check that has never failed is a claim.

Measured 2026-11-29 (your-extension-project exercise timer, pull request #123): a five-pixel progress segment lifted 62px the instant the pointer entered the player, the old check exited 0 with `failures: []` against a highlight no mouse could reach, and the rewritten check exited 1 with three failures on that same behaviour armed in a copy.

[[a-presence-assertion-passes-on-the-apps-own-fallback]] · [[absence-needs-a-probe-that-could-see-presence]] · [[a-control-must-match-the-probes-shape]] · [[a-settings-layer-reasserts-on-the-elements-own-events]]
