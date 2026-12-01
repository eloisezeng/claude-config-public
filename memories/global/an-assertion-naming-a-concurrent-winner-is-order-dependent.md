---
name: an-assertion-naming-a-concurrent-winner-is-order-dependent
description: A test that names WHICH of two genuinely concurrent requests wins asserts the scheduler, not the product — derive the winner from the observed outcome
metadata:
  type: feedback
  scope: global
---

A test firing two requests at one resource and asserting that a NAMED one wins is asserting the
scheduler. Where the two differ only in fields the code under test does not read, nothing in the
product decides the winner, so the assertion passes on whichever machine it was written on and
reddens elsewhere — and it reddens with a perfect product underneath it, since every other assertion
about the race (exactly one success, one refusal, one row) holds.

**Derive the winner from the observed outcome** and keep the property: read which answer succeeded,
then assert the stored row names THAT one. The derivation is not vacuous when the two sides are
independent artifacts — the winner from the responses, the claimer from the database — so an
implementation stamping the loser still fails. State the loser's absence separately, or a third
contender added later satisfies the first line by elimination.

**Classify the siblings before calling it a class.** A neighbouring block naming a winner is usually
CORRECT, because there the product decides from an input (the request presenting the nonce wins, the
one carrying the matching digest wins), and the name is that input's own contract. Measured: of three
such blocks in one file, exactly one had no determinant, and it was the only one that flaked.

**Prove it in both orders on a COPY.** Dispatch the two racers swapped and require the repaired file
green; then run the PRE-FIX assertion in that same swapped order and require it to reproduce the
original failure byte-for-byte. Without the second half you have not shown the fix changed anything.
A suite honouring a root-override variable (`SITE_ROOT`) lets the copy run against the real tree, so
the tracked file is asserted unmodified throughout — `[[never-arm-a-fault-in-an-auto-syncing-tree]]`.

Related: `[[an-intermittent-failure-is-a-rate-not-an-environment]]`,
`[[a-skipped-file-makes-a-green-run-a-different-measurement]]`,
