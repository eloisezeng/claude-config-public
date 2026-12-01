---
name: an-echoed-value-is-not-the-parameter-it-passed-through
description: Asserting a submitted value on the response that echoes it cannot tell "carried through to the consumer" from "re-written on the way out" — read it at the consumer's own parameter, binding the signature
metadata:
  type: feedback
scope: global
---

A test that submits a value and asserts it on the RESPONSE BODY is making a claim about the bytes
the boundary answered, and two different implementations answer the same bytes: one that hands the
value to its consumer, which carries it onward, and one that hands the consumer something else and
writes the submitted value onto the serialised answer afterwards. The echo is not the parameter.

**Why:** the whole point of such a value is that some interior function ACTS on it, and the response
is downstream of that action. Measured on a practice-window transport with three request paths: of
seven mutants, the two that made a route drop the window on the way to its producer had **no killer
anywhere in the tree** until a row read the window at the producer's own parameter — every existing
row compared `resp.json()["window"]` to a literal the test itself had posted, and both halves moved
together.

**How to apply:** spy at the consumer and record the ARGUMENT, not the result. Read it by BINDING
the real callee's signature (`inspect.signature(real).bind(*args, **kwargs).arguments[name]`) rather
than by `kwargs[name]`: callers do not agree on the spelling — two routes passed the value as a
keyword and the third passed it POSITIONALLY, so a `kwargs` read answers `None` for that one and
reads as a defect in the route. Then arm a mutant on the instrument itself, so the file's claim
about its own spy is a property and not a comment. Assert the recorded list's LENGTH in every row,
because "the spy was never installed where the consumer reads" and "the consumer got the right
value" both leave a single-element assertion looking plausible, and a lazily-imported callee must be
patched where it is imported FROM, not in the importer's namespace.

Derive the test's EXPECTATION from the submission through the boundary's own rule rather than typing
a second copy of it, and drive at least TWO distinct submissions per path — one submission cannot
tell a derived expectation from a hard-coded one. See
[[an-expectation-composed-from-the-subject-cannot-see-its-defect]] for the cost of deriving it from
the subject instead: pin the derivation itself against literals in one row, or a defect inside the
shared rule moves the implementation and the expectation together and no derived row can see it.
Related: [[a-mutants-killer-is-decided-by-which-input-difference-the-assertion-rests-on]],
[[absence-needs-a-probe-that-could-see-presence]].
