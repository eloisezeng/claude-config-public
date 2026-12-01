---
name: a-fixtures-identity-can-collide-with-a-product-sentinel
description: A fixture whose identity equals one the product recognises specially fires a predicate's early-out, so every assertion built on that fixture passes vacuously; give the fixture a non-default identity and write the negative control first
scope: global
metadata:
  type: feedback
---

A fixture carries an identity — a url, an id, a slug — and if that identity is one the PRODUCT
recognises specially, a predicate's early-out fires before the logic under test runs.
Every assertion built on that fixture then passes for a reason that has nothing to do with the
claim, and the row reads as coverage.

**Why.** In the your-project repo, a test file's shared `base` fixture used
`videoUrl: "youtube:uJUBq1jDp4I"`, which is the identity of the shipped
`public/default-lesson.json`.
`storedLessonIsTooOldToKeep` short-circuits to false for the bundled default, so two assertions I
added about a saved lesson were vacuous: the predicate never reached the branch they were written
to pin.
The tell was a red on the assertion I expected to pass, which is the lucky direction.
The dangerous direction is the row that goes green and is counted as a test for years.

The collision is attractive precisely because the fixture looks realistic: a real identity copied
from the product is the careful-looking choice.

**How to apply.** Give a fixture an identity that is deliberately NOT one the product treats
specially — a visibly synthetic one — and name in a comment which special-casing it is avoiding,
so a later reader does not "fix" it back to the realistic value.
Write the NEGATIVE control first and assert it, because a predicate that answers the same way for
every input cannot be caught by adding more positive rows.
When a new row reddens unexpectedly, read it as a claim about the FIXTURE before touching either
the subject or the assertion, and measure which conjunct actually moved.

This is the sentinel-identity sibling of
[[a-fixture-copied-from-production-pre-seeds-the-answer]]: there the copy carried the expected
ANSWER, here it carries an identity that skips the question.
Related: [[a-fixture-helpers-default-pins-the-swept-axis]],
[[plan-assertions-need-reachable-alternatives]], [[a-guard-must-be-satisfiable-not-just-failable]],
[[moving-an-answer-to-a-new-field-leaves-the-old-guards-reading-unanswered]].
