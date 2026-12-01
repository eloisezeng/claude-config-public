---
name: a-vacuous-assertion-compares-a-value-to-its-own-definition
description: An assertion whose two sides are a value and the expression that DEFINES it cannot fail — a mutant moving the definition moves both sides together, so the row reads green while proving nothing; assert the PROPERTY the definition was meant to secure, and pin the value as a literal somewhere outside what is under test
scope: global
metadata:
  type: feedback
---

A derived constant invites a test row that restates its derivation.
`SERVER_PROTOCOL_VERSION = PROTOCOL_VERSIONS[0]`, asserted as `PROTOCOL_VERSIONS[0] === SERVER_PROTOCOL_VERSION`, **cannot fail for any input**: the two sides are one expression written twice.
It looks like a pin on an ordering requirement and is a tautology.

The tell is not visible by reading the assertion, because it reads as a sensible claim.
It is visible under a mutant that moves the DEFINITION: reorder the list, and both sides move, and the row stays green.
That is the only cheap way to find this class, and it is why a mutant on a value you believe is pinned is worth arming even when the row looks obviously correct.

**The repair has two halves, and one alone is not enough.**

First, assert the PROPERTY the derivation was meant to secure, not the derivation.
"The fallback is the newest recognised version" is secured by the list being in descending date order, so assert the ordering over every adjacent pair.
That survives a reorder because it is a claim about the list rather than a restatement of how one name is computed from it.

Second, pin the value as a LITERAL somewhere outside the thing under test.
An ordering property still passes for a correctly-ordered list of entirely wrong values, so one row has to name the expected value in bytes — and name it in a place a change to the list does not also change.

The general shape: whenever a test's expected side is *computed from the subject*, ask what a mutant in the subject would do to the expected side.
If it moves it, the row is measuring nothing. This is the same defect as an expectation composed from the subject, and it hides best on exactly the values a reader assumes are already guarded.
