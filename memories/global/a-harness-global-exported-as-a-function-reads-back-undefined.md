---
name: a-harness-global-exported-as-a-function-reads-back-undefined
description: A browser-test harness that exposes some observables as values and others as functions has no mechanism making its readers agree, and the mismatch surfaces as a TypeError at the caller, not at the read
metadata:
  type: feedback
scope: global
---

A browser test reads page state through a global the harness planted, and `page.evaluate` serialises what its callback RETURNS.
A function is not serialisable, so a reader that returns the global itself when the harness exported a function receives `undefined`.
The read succeeds silently.
The red arrives at the caller's next property access — `.filter`, `.map`, `.length` — and names the SPEC's line for a defect that lives in the harness's export.

**The class is the two shapes, not the one site.**
A harness of any size ends up exporting accumulating observables as live arrays (`const refusals: string[] = []; global["__x"] = refusals`) and computed ones as functions (`global["__y"] = () => read()`), and each reader has to match its own export by hand.
Nothing in the compiler checks the pair: both sides are cast through `Record<string, unknown>`, so the cast erases exactly the fact that would have failed.
CENSUS BOTH SIDES before changing either — list every global the harness plants, classify each value-or-function, and read each spec-side reader against it.
The count is the whole signal: in one measured case nine of ten agreed and the tenth was the only accumulating observable exported as a function (`__extEvents`), which two e2e cases failed on with `Cannot read properties of undefined (reading 'filter')`.

**Fix it by making the shapes agree, not by patching the one reader.**
An accumulating array that is only ever pushed into has no reason to be a function; export it like its siblings and every reader written the sibling way is then correct as written.
Reserve the function shape for observables that must COMPUTE at call time (a DOM query, a live predicate, an action).

**Give the reader a named refusal in the same change**, because the loud-at-the-wrong-subject half survives the fix:
`expect(Array.isArray(read), "the harness exposes the events it emitted as a readable list").toBe(true)` turns the next occurrence into a sentence naming the harness instead of a `TypeError` naming the caller.

Related: [[a-missing-check-may-fail-loudly-at-the-wrong-subject]] · [[a-test-environments-parser-deletes-the-property-you-assert]] · [[fix-the-class-not-the-reported-instance]]
