---
name: a-prescribed-remedy-names-a-function-whose-scope-excludes-the-new-case
description: A brief that says which function to extend has already decided where the search looks, so a new member whose instances live outside that scope is unreachable by the prescribed extension — measure the named function's own scope before extending it, and ship the negative control that measures why
scope: global
metadata:
  type: feedback
---

A converged spec or brief often prescribes the remedy at function granularity: "`Found` and
`findInItem` are EXTENDED with a recognition rule per new kind." That reads as a complete
instruction, and following it compiles, type-checks and passes its own new tests. It can still
leave the feature dead, because naming the function silently decided the SCOPE the search runs
over, and the brief's author was reasoning about the kinds that already existed.

Measured 2026-11-28. `findInItem` searched only the descendants of a member of a repeated item
group; the group itself had to have at least two members and was chosen by a score over the test's
other kinds, with a zero-scoring group skipped outright. The two new kinds were page SINGLETONS — a
watch page has one video player, not a list of them — so for a test naming only those two kinds
every repeated group on the page scored zero, the group selector returned `null`, and the step the
brief prescribed handed back an empty list for every part. The prescribed extension was necessary
and could not be sufficient.

**Before extending the named function, run its scope as a measurement:** build the real input,
call the function the brief names, and print what the consumer reads. If the new member's instances
cannot be inside that scope, the fix is a second pass at the scope the member actually lives in,
and the brief's wording is a deviation to record in the brief in the SAME commit rather than a rule
to satisfy literally.

**Ship the negative control, not just the new branch.** The test that matters is the one asserting
the prescribed path alone returns nothing for the real input — it is the measurement that made the
new branch necessary, and without it the next reader reads the extra pass as gratuitous and the
deviation as a liberty. Extend the named function too, where its rule is meaningful for the
degenerate case (an input that really does embed one instance per item), so the deviation adds a
scope rather than replacing one.

The sibling rule for a scoped selector is [[scoping-the-selection-does-not-re-key-the-quota]]: one
requirement, two sites, different keys. This is the same split one level up, between a remedy's
NAMED site and the site the new case can be seen from.
