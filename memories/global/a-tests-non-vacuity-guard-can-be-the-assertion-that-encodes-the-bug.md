---
name: a-tests-non-vacuity-guard-can-be-the-assertion-that-encodes-the-bug
description: "A test whose TITLE is still correct can carry the bug in its INSTRUMENT, and then the assertion a correct fix reddens is the NON-VACUITY guard, not the claim — re-point the instrument, never weaken the claim"
metadata:
  node_type: memory
  type: feedback
  scope: global
---

A test rewritten while a bug was live keeps its claim and swaps its *instrument* for
one the broken behaviour can satisfy. Its title stays true, its comment block explains
the substitution honestly, and it usually cites the bug's own lane as an open
question. When the bug is fixed, the assertion that reddens is not the claim — it is
the **non-vacuity guard**, the line that existed to stop the instrument reading
`0 === 0`.

**That red is the strongest possible signal that the test, not the fix, is what needs
editing**, and it is easy to misread in the opposite direction, because a failing
`expect(difference).toBeGreaterThan(0)` looks like the fix made something stop
happening.

**How to apply:** when exactly one test reddens on a fix and the failing line is a
floor, a `toBeGreaterThan`, a "these must differ" or a count-delta rather than the
property in the title, read the test's comment before touching either side. Then:

- Keep the title and every other line. Re-point the *instrument* at the restored
  rule, usually from a DIFFERENCE back to an ABSOLUTE equality.
- Keep a non-vacuity anchor, and move it to a quantity the fix does not set to zero
  (the first measurement's own magnitude, rather than the gap between two).
- State in the comment what the alternative outcome now is, so the equality still
  discriminates: say what a broken implementation would make the number do.
- Rewrite the stale comment in the SAME change, including any lane reference that
  presents the bug as unresolved, and keep that reference as the record of where the
  decision was taken rather than deleting it.

**Why:** an end-to-end test titled "the content script is injected once, however many
times your-extension-project is pressed" had been re-pointed to assert that two presses placed a
DIFFERENT number of nodes, because the apply path rolled nothing back and a second
press stacked a second set (measured 3, 6, 9); the comment said so and cited the lane.
The fix made an apply replace rather than stack, so `twice - once` became 0 and the
non-vacuity guard was the single red in a 259-test suite. The repair was
`expect(twice).toBe(once)` with the existing `expect(once).toBeGreaterThan(0)` as the
floor: the absolute equality still carries the injection claim, because a second copy
of the script would place a second set beside the first and the count would see it.
Every other line of the test was untouched.
