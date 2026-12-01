---
name: extracting-a-seam-leaves-its-real-implementation-untested
description: A dependency seam proves which value the caller ASKED for and nothing about what the real implementation does with it, so the default implementation becomes a new untested edge
scope: global
metadata:
  type: feedback
---

Extracting a seam to make a value assertable SPLITS the path the old test covered, and the half below the seam keeps no test at all.
The seam proves which value the CALLER asked for; the real implementation handed that value is now reached by no assertion, and every test in the file passes for an implementation that ignores its argument entirely.

Measured 2026-11-28 in your-extension-project: a review finding said a 40 ms deadline test passed for a 2-second abort, so `arm: Deadline` was injected, required and never defaulted, and the test asserted the exact value armed.
That closed the finding from the client's side.
`realDeadline`, the production implementation, was then tested by arming it with `ms = 0` and by cancelling it synchronously — so `realDeadline = (ms, fire) => setTimeout(fire, 0)` passed every test in the file, and the original defect survived one level down.

**Why:** the seam makes the value VISIBLE to the test, which feels like the whole property, and the implementation below it is usually three lines that look too simple to test.
Those three lines are the only place the value meets the real world.

**How to apply:**
- After extracting any seam (a clock, a fetch, a store, a randomness source), ask what its DEFAULT implementation now does that nothing asserts, and write that test in the same commit.
- Test the implementation by READING its own outgoing call — substitute the global it uses and assert the argument it passed — rather than by waiting on its effect. Asserting that a timer fired "eventually" is true whatever delay it was given, and it measures the machine; asserting the delay handed to `setTimeout` measures the code (`[[wall-clock-ceilings-measure-the-machine]]`).
- Arm the mutant at the implementation, not at the seam: a mutant inside the seam's consumer is killed by the seam's own assertion and tells you nothing about the half below it.
- Keep both halves. The seam assertion and the implementation assertion separate different states, and dropping either leaves a version that passes.

This is the mirror of [[an-ambient-reader-is-not-covered-by-an-injected-value]]: that one is about the reader with no call site to be missing, this one is about the implementation with no caller to assert it.
Related: [[a-mutant-must-arm-where-the-consumer-reads]], [[a-layer-with-the-same-effect-may-not-establish-the-property]].
