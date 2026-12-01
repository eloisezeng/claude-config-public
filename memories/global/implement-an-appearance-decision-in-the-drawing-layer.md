---
name: implement-an-appearance-decision-in-the-drawing-layer
description: "A decision scoped to what a thing LOOKS like must be implemented where the thing is drawn — writing it into the value's own field hands the new meaning to every other reader of that field, silently"
metadata:
  type: feedback
scope: global
---

When a decision says a thing should LOOK different — a band drawn wider, a row stretched to an edge, a label placed elsewhere — implement it in the layer that draws, and never by changing the value the drawing reads.
A field like `startSec` usually answers more than one question (where to draw, where to seek, where to loop, what to record, what to export), and rewriting it hands the appearance decision to every one of those consumers at once.
The decision itself will often say so in a clause that is easy to skim past: "clicks/counts/phrases unchanged", "display only", "no behaviour change".

**Why:** on 2026-11-17 a settled decision read "Draw the intro label AND the first eight-count bar from the window start … Clicks/counts/phrases unchanged".
It was implemented by setting the first section's own `startSec` to the practice window's start, and that field is also where a click on the band starts the loop — so "play the intro" began 5.02 s early, on a run-up holding a 2.7 s silence and no count, in front of every lap.
The implementing commit even argued for it in prose ("looping the intro plays the five beats the dancer hears as its run-up"), which is a product decision nobody had taken.
The same commit had already got it right for the sibling row, drawing the first BLOCK wider while deliberately leaving the block's own `startSec` alone, so the correct shape was already in the file.
It survived the author's own review and a green subset, and the full suite caught it as two reds in a spec the decision's "tests to update" list did not name — because that spec was about behaviour and the decision was about appearance, so nobody thought to look there.

**How to apply:**
- Before implementing an appearance decision, list every consumer of the field you are about to write to, and ask of each whether the new meaning is TRUE of it. One falsehood means the change belongs in the drawing layer.
- Look for the sibling that already solved it. A row, a column or a component next to yours has usually met the same rule, and its comment says which half it deliberately left alone.
- Read the decision's own scope clause as a REQUIREMENT, not as reassurance — it is naming the readers you are about to break.
- The test that catches this is the one the decision does not list, so run the FULL suite rather than the tests the decision enumerates; an appearance decision's blast radius is behavioural by definition of the bug.
- Where the drawn value and the semantic value now differ on purpose, assert the DIFFERENCE (not "near enough") and derive the expected position from an artifact drawn on the same axis, so the exception cannot quietly collapse back into equality.
