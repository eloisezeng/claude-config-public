---
name: a-decorations-box-is-not-its-ink
description: A clip moves PAINT and never the box, so every geometric or hit-test assertion about a decoration is blind to a clipping defect by construction — and blind the other way too, since a light switched off keeps a perfect box; only a differential PHOTOGRAPH of the same strip with and without the thing's own paint asks what the user sees, and it needs a null-comparison control first
metadata:
  node_type: memory
  type: feedback
  scope: global
---

When the defect a user reports is about **paint** — a glow cut off square, a shadow with an edge, a gradient that stops — the obvious assertions are the two that cannot see it.

**A clip changes what is PAINTED and never the box.** Measured 2026-11-17 in chromium, webkit and firefox: with the exact production clip armed on a spotlight's ancestor, the reconstructed box still read **110.0px above the podium's top edge, unchanged**. A test asserting "the light reaches above the podium" passes with the defect fully present. The box reading is still worth keeping — it catches a rise quietly shortened or lengthened — but it must be labelled as the question it answers, or the next reader deletes the ones that work.

**Hit testing sees the clip and not the ink.** Clipped-away paint is not hit-tested, so `document.elementsFromPoint(x, y).includes(el)` flips to false under the clip and back — a real, engine-portable probe of the *mechanism*. But `opacity: 0`, `background: none`, or a gradient whose colour stops have gone `transparent` all leave a box that is the right size and still hit-testable. Measured: a mutant turning two gold stops to `transparent` passed every box and hit-test assertion in all three engines.

**Only a photograph asks what the user sees.** Clip a `page.screenshot` to the strip the decoration is supposed to paint, take it twice — as the page is, and with the decoration's own `background` removed — and require the two buffers to **differ**. Then arm the defect and require the same pair to be **identical**: under the clip the thing contributes no ink there at all. That pair is the symptom, stated as a picture, and it needs no PNG decoder.

Three things this costs, each found by a control rather than guessed:

- **Take the null comparison FIRST.** Two photographs of an untouched page must be byte-identical before any claim rests on the comparator. They were not: the page's "settled" flag meant a modal had been *asked for*, and its scrim was still fading in over everything (`playState: "running"`). Dismiss what a user would dismiss, then run every remaining animation to its end — `document.getAnimations()`, `finish()` not `pause()`, because a fill-`both` fade paused mid-way measures a dimmer decoration than ships.
- **Take it at the SHAPE the real comparisons use, and never at a bigger one that looks more thorough.** Measured 2026-11-29: two `fullPage` shots of a settled 1280x22900 mockup differed in **3 of 20 pairs** — 2,342 pixels of 29.3 million, every one an anti-aliased edge of a small blue bullet, spread from y=556 to y=22771. That is the rasterisation of an extreme-height capture, not the page, and nothing in the suite reads a page that tall: the comparisons photograph one surface each. The same page's **element** shots were 20 of 20 identical on all five surfaces. A control measured at a shape nobody compares is a second measurement, not a control.
- **The screenshot option that hides motion is not settlement, and it makes its own noise.** `animations: "disabled"` delivers the effect while leaving the page animating, which is the usual half of this. The measured half: on a page reporting **zero** animations, one such shot in seven differed from its own neighbour, so the option was the only divergence left. Settle by a preference the page's OWN stylesheet answers (`reducedMotion: "reduce"` against its `prefers-reduced-motion` rule took `document.getAnimations()` to empty), assert that emptiness at the page, and leave the option at its default. Pin it with the no-preference run as a positive control requiring the shots to DIFFER, or deleting the preference leaves the whole file green.
- **Scope the equality to the thing itself.** "The clipped strip looks like a strip with no decoration" is the natural phrasing and it is wrong: a clip takes everything that reached out of that box, and something else usually did too (here, a crown from inside the clipped subtree). Compare *with and without the decoration's paint, under the clip* instead.
- **The decoration's own centre is not the container's.** Read the position from the property the stylesheet sets, then assert the centre lands inside the element it belongs to — derived, never as a percentage. Without that, deleting the rule that moves a winner's light to the winner leaves it whole, unclipped, the right height and painted, over the loser, with every other assertion green.

Related: `[[a-quality-check-cannot-see-that-its-input-was-damaged]]`, `[[absence-needs-a-probe-that-could-see-presence]]`, `[[a-surviving-mutant-may-mean-the-property-is-unobservable]]`.
