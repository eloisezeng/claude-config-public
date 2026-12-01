---
name: a-uniform-translation-is-invisible-to-a-pairwise-geometry-assertion
description: A mutant that offsets a SHARED selector moves every member equally, so an overlap or spacing assertion comparing members to EACH OTHER cannot see it — and the survival is the mutant's defect, not the test's.
metadata:
  type: feedback
  scope: global
---

A geometry assertion that compares rendered boxes to EACH OTHER — "these two do not overlap",
"these are 32px apart", "this one is above that one" — is invariant under translating the whole
group, by construction.
So a mutant armed on the SHARED selector (`.panel { position: relative; top: -96px }`,
a margin on every row, a transform on the container) moves every member by the same amount and the
assertion reads identical values both runs.
It reports SURVIVED, which looks exactly like a weak test and is not one.

**How to arm it instead.** A mutant for a pairwise claim has to move ONE member relative to
another, so it targets a single member (`#onePanel { ... }`) or it defeats the SEPARATION rather
than the position (a negative margin that pulls the next sibling up into its neighbour, a dropped
`gap`, a `display` change that un-stacks them).
The strongest shape leaves every `position` keyword exactly as the fix wrote it and overlaps the
boxes anyway: that one kills an assertion reading the rendered rect and spares an assertion that
merely read the computed `position` property, which is the whole reason to assert geometry over
source — measured in your-university-scheduler `#10`, where mutant `b`'s first shape survived and its
re-pointed form (`margin-bottom: -200px`, every `position` correct) was killed by one assertion.

Before re-pointing, ask which of the three it is: a defect in the SUBJECT, a weak TEST, or a mutant
that could not express the difference — `[[a-surviving-mutant-may-mean-the-property-is-unobservable]]`
covers the third cause from the product side and this covers it from the mutant's.
Pair the pairwise claim with one ABSOLUTE anchor (the group's own container, or "this box's centre
lands inside the element it belongs to, derived") so a translation of the whole group is not
unobservable to the file either — `[[a-decorations-box-is-not-its-ink]]`.
