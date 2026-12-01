---
name: an-inherited-remedy-rests-on-a-field-you-have-not-counted
description: A note's recommended fix names a field it read in the TYPE, not in the data — count that field's values across the affected population before adopting the remedy
metadata:
  type: feedback
scope: global
---

An inherited lane note, brief or review finding that recommends a remedy almost always names the
mechanism it would use — "key it on the time window; `Section` already carries `startSec`/`endSec`,
and the timeline already positions bands by it, so the primitive exists and needs no new concept".
That sentence is a claim about the TYPE. The author read an optional field's declaration and a
consumer that uses it, which is exactly the evidence a code reader can gather without opening the
data. It is not a claim about the VALUES, and an OPTIONAL field is optional because something does
not fill it.

So before adopting a handed-forward remedy, COUNT the field across the population the fix is for,
not across the population you happen to have a fixture for. Measured: every one of the committed
default lesson's twelve sections carried `startSec: null` and `endSec: null`, and the two sections
the fix existed for — the only unlined ones — were among them. Worse, the value was *derivable*
only through the very indices whose movement was the defect (`rephase` computes a section's drawn
times as `segments[sec.startSegment].startSec`), so the proposed key would have moved at exactly the
moment the old key moved. The remedy was not merely unavailable; it was the same bug wearing a
different field's name.

The same count also re-sizes the work. Measuring who can even HOLD the broken state is usually
cheaper than the fix and routinely narrows it: here the producers all minted the field the lane
said was missing (`REQUEST_LESSON_SECTIONS` was the empty tuple, and all three section builders set
a line span), so the affected population collapsed from "five per-lesson stores" to two hand-added
sections on one bundled lesson — which is still a real defect with a named writer, and is a
different fix from the redesign the note implied.

Write the refutation into the note itself in the same change, naming the field and the count, or the
next seat adopts the same remedy from the same sentence.

Related: [[an-inherited-environment-fact-is-a-stale-measurement]],
[[a-fixture-field-with-no-reader-places-nothing]],
[[answer-five-written-questions-before-implementing]],
[[counting-a-set-is-not-classifying-it]].
