---
name: load-is-not-font-readiness
description: "A rendered-geometry assertion taken after `load` can measure a fallback face and re-measure the real one, so the box moves with nothing on the page having changed and the red accuses whatever ran between the two reads — await `document.fonts.ready`, ASSERT `document.fonts.check`, and require the box equal across two reads"
metadata:
  node_type: memory
  type: feedback
  scope: global
---

`waitUntil: "load"` does not wait for a web font that is first asked for by text drawn AFTER the document loaded — a harness script that mounts a component, a client render, anything that puts the first glyph on screen late. The face arrives, the text is re-laid out, and **the element's rendered box changes with nothing on the page having changed.**

The cost is not the red, it is WHERE the red lands. Measured 2026-11-29 on a browser spec comparing a pill's painted edge: the element was **99.55 pixels wide and then 98.48**, a 1.07-pixel move, and it surfaced as an assertion that a deliberately armed `clip-path` "must not move the box" — a loud failure at a party that had done exactly what it was told, phrased in the test's own vocabulary, so the next reader debugs the clip. A sibling case in the same file, which happened to run first and warm the cache, passed.

**Readiness is two measured properties, not a wait.**

- `await document.fonts.ready` — the page's own statement that no face is still loading. Await it AFTER the thing that draws the first glyph, not before.
- `expect(document.fonts.check('<weight> <size> "<family>"')).toBe(true)` — the statement that the face is actually available. The computed `font-family` is NOT this signal: it reads the family the stack ASKS for whether or not it resolved, so an assertion on it is green on a fallback.
- Read the box TWICE and require the two equal, as an assertion rather than a wait. A page still moving for its own reasons then names itself instead of making the next assertion report a defect in whatever ran between the reads.

Put all three in one `ready(page)` the whole file calls, and call it from every spec on that harness page: a suite comparing rendered geometry has this exposure at every case, and the one that warms the cache hides it from the others.

Related: [[a-fixed-frame-count-settle-is-load-fragile]] · [[a-missing-check-may-fail-loudly-at-the-wrong-subject]] · [[a-decorations-box-is-not-its-ink]] · [[a-test-environments-parser-deletes-the-property-you-assert]].
