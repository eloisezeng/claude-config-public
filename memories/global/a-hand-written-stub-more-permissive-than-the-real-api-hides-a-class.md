---
name: a-hand-written-stub-more-permissive-than-the-real-api-hides-a-class
description: A hand-written stub that ACCEPTS what the real API refuses makes a whole defect class unobservable, and the tell is that correcting the stub reddens nothing
metadata:
  type: feedback
scope: global
---

A hand-written stub for a browser or platform API is chosen so that an assertion measures YOUR
code rather than someone else's parser, which is right.
The cost is the other direction: wherever the stub ACCEPTS an input the real API REFUSES, every
defect that lives on that refusal is invisible, and the suite reads green for a reason that has
nothing to do with the code being correct.

Measured on `testlib/fake-dom.js` in the exercise-timer extension.
Its `insertBefore(child, reference)` pushed the child to the end when the reference was not a
child of the parent.
Chrome 158, measured rather than recalled, throws
`NotFoundError: Failed to execute 'insertBefore' on 'Node': The node before which the new node
is to be inserted is not a child of this node.`
and leaves the node exactly where it was.
The webcam split saved the video element's next sibling at `show()` time and restored it at
`hide()`; YouTube rebuilds its own controls while the video plays, so that anchor could be gone,
and in a real browser `hide()` threw at the restoration and skipped every later step of
teardown: the camera stayed on, the split stayed in the player, the listeners stayed attached.
Seventeen webcam tests covered that code and none of them could fail.

**The diagnostic is the correction's own blast radius.**
Making the stub throw as Chrome does reddened NOTHING — 234 tests passed either way — which is
what proves the suite was BLIND rather than merely lenient: not one existing test had ever
reached the refusing case.
Had the correction reddened existing tests, those tests would have been the finding instead.

So: when a finding names a platform refusal, do not reproduce it against the stub first.
Measure the REAL API's refusal (its error name, its message, and what it leaves behind), teach
the stub to refuse the same way with the measurement quoted beside it, and only then take the
red.
Enumerate the stub's other forgiving edges in the same pass — an accepted bad argument, a
silently coerced type, a missing-node lookup answering `null` where the real one throws — because
each one is the same class at a different site.
See `[[a-test-environments-parser-deletes-the-property-you-assert]]` for the opposite failure,
where the environment is STRICTER than the product and the assertion measures the harness.

Measured a second time in the same extension, on the fake `AudioContext`.
Its `resume()` always moved the context to `running`, so every beep read as audible and the
finding "the context is never resumed" was unobservable: the suite could not tell a silent
workout from a heard one.
A browser resumes a suspended context only when `resume()` is called from inside a user-gesture
handler, so the fake now resumes only while a gesture is in progress, and the instrument pins
BOTH directions -- a resume outside a gesture must NOT take effect.
The rule generalises past inputs to PERMISSIONS and POLICY: model the platform's refusals, not
only its method names, and give the fake a way to refuse before trusting what it reports.

It also catches a helper nobody would call a stub.
A unit test's `decode = (b64) => Buffer.from(b64, 'base64').toString('utf8')` stands in for a page
that decodes with `atob`, and Node's base64 decoder accepts `-` and `_` as readily as `+` and `/`
while `atob` refuses them outright.
Both of a base64url round trip's INVERSE substitutions were therefore unobservable: the mutants
deleting them survived every assertion in the file, including a freshly strengthened one, and died
only once the helper refused the characters `atob` refuses.
So when a mutant survives an assertion you just wrote to kill it, read the DECODER, reader or
comparator the assertion runs through before concluding the property is unobservable.
