---
name: moving-an-answer-to-a-new-field-leaves-the-old-guards-reading-unanswered
description: A feature that moves an answer from one field to a new one leaves every pre-existing predicate testing the OLD field's presence reading "unanswered" for the new fully-answered shape, with no compiler census, and some of those predicates delete data
scope: global
metadata:
  type: feedback
---

When a feature MOVES an answer out of one field and into a new one, every pre-existing predicate
that tested the OLD field's PRESENCE as a proxy for "has this been answered?" now reads
"unanswered" for the new, fully answered shape.

The compiler says nothing, because both fields are optional and the old one is still read.
The new field is purely additive, so the build, the types and the review all pass.
The defect is that the only shape the new feature produces is the shape the old guards refuse.

**Why.** In the your-project repo, confirming the "1" moved from one lesson-level `beatOneBeat` to a
per-phrase `phraseOnes` array.
A fully confirmed per-phrase lesson has no `beatOneBeat` BY DESIGN, so the pre-existing
`lessonPredatesTheTap` — which asks "is `beatOneBeat` absent, and does this lesson still need one?"
— returned true for every per-phrase lesson there can ever be.
The new sharing gate could therefore refuse but never PASS for the feature's own output.
The route test that "proved" it worked passed on an inherited legacy `beatOneBeat`, which is the
one shape the feature does not produce.

The second consumer of the same predicate was worse than a refusal.
`storedLessonIsTooOldToKeep` would DELETE a saved, fully confirmed lesson carrying the dancer's
own progress, because the lesson looked like one from before the feature existed.
A refusal is visible; a deletion of someone's work is not.

**How to apply.** Before shipping the new field, enumerate every reader that decides keep,
refuse, serve or delete over the blob that now carries it, and evaluate the NEW shape against
each one — not the old shape, and not a fixture that still carries the old field.
Hunt the readers that test a field's PRESENCE rather than its value, because those are the ones
whose question the move silently changed.
Fix the class at the shared predicate so every consumer is repaired in one change, rather than
one consumer at a time; here a single guarded early-out at the shared predicate repaired both the
refusal and the deletion, and a test row covering BOTH consumers is what pins it.
Write the negative control FIRST, so the row proves the predicate still refuses what it should.

widened type leaves every `if (state)` reading one branch, here a moved answer leaves every
presence test reading one meaning.
It is the opposite direction from
[[a-load-time-migration-can-move-a-row-into-a-deleted-population]], where a transform SUPPLIED the
conjunct a refusal needed; here the feature REMOVED the conjunct the refusal read.
Related: [[a-new-first-guard-retires-the-old-ones-coverage]],
[[deleting-a-fields-last-writer-leaves-its-readers-live]],
[[a-fixtures-identity-can-collide-with-a-product-sentinel]].
