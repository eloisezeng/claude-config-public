---
name: a-two-way-set-equality-is-blind-to-what-its-shared-predicate-drops
description: A guard asserting two derived sets equal in both directions cannot see any member the predicate feeding BOTH sides rejects, so the strongest-looking completeness check is fail-open on exactly one class
metadata:
  type: feedback
scope: global
---

A completeness guard that derives two sets and asserts them equal in BOTH directions looks maximally
strong: nothing can arrive uncovered and no exemption can name a non-member. It is still fail-open
for one class, and the class is invisible to the assertion by construction: **any member that the
predicate feeding both sides rejects is absent from both sides, so the equality holds.**

Measured twice in one change, 2026-11-30, in two unrelated guards:

- A copy-coverage census derived its layer set and its covered-strings set through one
  `isWalkable` test that accepted only `typeof v === "object"`. A copy layer written as a CALLABLE
  object with copy on its properties therefore dropped out of the derived layers AND out of the
  covered strings, and the two-direction equality read green. The hole was not the equality; it was
  the shared predicate.
- A colour guard derived its colour names from a line-anchored regular expression (two spaces, a
  double-quoted value, a semicolon, end of line) and reconciled them against a mockup table in both
  directions. `const WARNING_BG = "#f00"; // urgent` matched neither side, so an unchecked colour
  passed. A single quote, an unusual indentation and a two-line declaration each hid one the same
  way.

**Why:** a two-way equality constrains the two sets relative to each other and says nothing about
either one's relationship to the world. The predicate is the only thing that reaches the world, and
it is upstream of both sides, so its blind spot cannot appear as a difference.

**How to apply:** when you write or review a bidirectional set-equality guard, do not ask whether
both directions are asserted. Ask what populates each side, and whether ONE function populates
both. Where it does:

1. Give the predicate its own test with a positive case per SHAPE the real world produces, plus one
   negative control. Shapes, not instances: a callable, a single quote, an odd indentation, a
   wrapped declaration, a nested member.
2. Prefer a route that is not your own lexer. The module's own exports read through the language's
   parser (`Object.entries(await import(...))`) answers "what layers exist" without a regular
   expression; a second independent census over the SOURCE then reports what the export route cannot
   see, such as an unexported constant.
3. Compare VALUES rather than counts, so a member aliasing a sibling does not redden a correct
   change, and state the bound the derivation still leaves open beside the assertion.
4. Mutate the predicate, not the sets: a mutant narrowing it back must fail a named test. A mutant
   inside either set's construction proves nothing about this class.

Related: [[a-guard-must-be-satisfiable-not-just-failable]],
[[a-guard-that-re-reads-source-as-code-is-lexing]], [[a-mention-is-not-a-property]],
[[absence-needs-a-probe-that-could-see-presence]].
