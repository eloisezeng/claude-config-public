---
name: a-fix-that-aligns-a-grid-retires-its-tests-discriminating-power
description: "a fix that makes two grids AGREE deletes the only state where the correct implementation and the wrong one disagreed, so the tests written for that state keep PASSING while proving nothing; find the one edge the fix cannot align (usually a TIME rather than a pixel), move the discriminating assertion there, and promote the retired case to the invariant the fix promises"
metadata:
  node_type: memory
  scope: global
  type: feedback
---

A fix whose whole content is "make A line up with B" — a block cut at a section boundary, a
column snapped to a row, a cache key narrowed to match its reader — removes the DISAGREEMENT
that every test about the misalignment was reading. Those tests do not go red. They keep
passing, and they now pass for both the right implementation and the one the fix replaced,
because the state that separated the two no longer exists for any input.

The reds you do get are a different thing and they arrive first, which is what hides this:
every such case shares a setup helper that pins the grid's SHAPE (a count of drawn elements, a
row length), so each one dies in the helper before its own assertions are evaluated. Fixing the
helper's number makes the suite green and leaves the retirement unexamined. Measured on the
your-project strip, 2026-11-18: 7 e2e cases reddened at the half note and all 7 died in their own
note-value helper on `toHaveCount(12)` against 13; behind that first failing step, 3 of them had
a subject the cut had made unreachable.

WHAT TO DO, in order.

1. Fix the shape constant, then RE-RUN to let the masked assertions speak. The number is not the
   finding; it is the lid.
2. For each case, ask what state its assertion needs and whether any input still reaches it. A
   case whose premise guard ("the subject really is off the grid") now fails is telling you the
   answer out loud. A case with no premise guard is the dangerous one: it passes silently.
3. Hunt the edge the fix CANNOT align, and expect it to be in a different unit from the one the
   test measures. The cut aligned every band edge in PIXELS, and the intro's loop start stayed
   5.02 s from its own block's first count, so the discriminating assertion moved from a pixel
   comparison to a time comparison on the same band.
4. Promote the retired case to the invariant the fix promises, quantified over every member
   rather than the one subject it used to name ("no band edge is off the drawn block grid" over
   all 12 bands, in place of "this one band starts mid block"). That is strictly stronger than
   what it replaces, so coverage goes up rather than down.
5. Where no reachable state is left at all, say so in the test file and NAME the two places the
   discrimination moved to, including any unit fixture that builds the unreachable state
   artificially. A deleted assertion with no forwarding address is how the next session
   re-derives the hole.

Related: [[a-new-first-guard-retires-the-old-ones-coverage]] (ordering takes coverage the same
way), [[a-ui-state-no-fixture-can-reach-ships-as-a-pure-decision]] (when the state was never
[[a-jobs-first-failing-step-hides-the-steps-behind-it]] (the masking mechanism).
