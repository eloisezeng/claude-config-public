---
name: a-presence-assertion-cannot-see-an-off-screen-control
description: A simulated DOM has no layout, so every assertion about a new panel's controls is about EXISTENCE; read each control's BOX in a real browser before calling the panel done.
metadata:
  type: feedback
scope: global
---

A hand-written or simulated DOM (`jsdom`, a stub) computes no layout, so a control it reports as present may be painted outside the viewport, behind another element, or off the top of its own container.
Every assertion such a harness can make is about EXISTENCE, and existence is not reachability.
The defect is invisible by construction: the element is in the tree, its text is right, its handler is bound, and the press that a human cannot make is one the harness makes successfully.

So the FIRST real-browser run of any new panel, menu or popover reads each control's BOX — `getBoundingClientRect()`, or the press's own coordinates — and not merely its presence.
A negative coordinate is the tell, and it is the whole finding.

Measured on 2026-11-29 in the Workout Split exercise timer: a 31-row Exercise list panel passed 23 node tests, and the sweep's first good run put the first row's "Rest first" button at `y: -109`, because the panel is appended to the PLAYER as a sibling of the overlay and nothing bounded its height against the room above YouTube's control bar.
The repair was a flex column with `max-height: calc(100% - <bottom> - <inset>)` plus `min-height: 0` on the scroller, after which the panel's top sat 19 px inside the player and the button was at `y: 133`.

Two corollaries, both measured in the same run:

- A panel appended BESIDE the overlay rather than inside it silently voids every selector scoped to the overlay's root; four of five first-run sweep failures were that, not the product — `[[a-new-detectors-first-run-measures-the-detector]]`.
- Defer PIXELS to the browser and assert only the DECLARATIONS in the unit test, because the simulated DOM's parser drops values it does not understand — `[[a-test-environments-parser-deletes-the-property-you-assert]]`.

Related: `[[a-presence-assertion-passes-on-the-apps-own-fallback]]` (presence versus identity), `[[a-fitting-container-reports-zero-headroom]]`, `[[a-second-surface-drawn-into-a-host-page-inherits-the-firsts-stacking-debt]]`.
