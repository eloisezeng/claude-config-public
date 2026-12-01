---
name: a-controls-zero-half-may-not-read-the-ambient-world
description: A control whose "nothing here" half reads the real machine is destroyed by the feature's own first success, and it fails only where the feature works
metadata:
  type: feedback
scope: global
---

A positive control usually ships with a zero half — "and with no subject, the detector says none" —
and the cheapest way to write that half is to read the ambient world before patching anything.
That half is a PREDICTION about the machine, and the feature under test is what falsifies it.

Measured 2026-11-22 (your-project analyzer, saved songs): the census control asserted `0 found` of
whatever the real audio roots held. Saving every analysis locally was the thing the arc had just
built, so the first time the user analyzed a song the assertion became false — and false forever, on
the ONE machine the gate exists for, while every other machine stayed green. The arc's own declared
done-check read `1 failed, 253 passed` with
`['saved songs: 2 found — Hyb31NC2F1E-…, jPCJIB1f7jk-…']`, and nothing in the failure said that the
test was asserting against the world rather than against a fixture.

CONSTRUCT BOTH HALVES. One root holding a subject, one root built and left empty; the detector is
asked about each. The control is then satisfiable on every machine, including the one that holds
real data — which is the machine whose answer matters.

Where touching the real world is still worth doing, split it off and ask it only what it can answer
EVERYWHERE: that reading it answers at all, in the shape the reader expects (one line, carrying a
count), never how much it holds. How much a machine holds is not a testable claim when both "the
dancer's recordings" and "none" are correct.

Read a failing control's assertion for its SUBJECT before debugging the detector: this one named
the machine, so the detector was never wrong. The same shape hides in any `assert <real thing> is
empty` — an empty inbox, no rows yet, a clean output directory, no sessions running — and each one
expires the first time the system it guards does its job. See
[[a-guard-must-be-satisfiable-not-just-failable]] for the failure direction, and
[[a-deliberately-exempt-member-breaks-every-population-guard]] for the sibling where a correct run
breaks a population claim.
