---
name: an-ordered-refusal-chain-needs-a-row-per-pair
description: A function checking N refusals in a stated order is pinned only by a row failing each PAIR at once, so the natural fixture set leaves one adjacent swap alive
metadata:
  type: feedback
scope: global
---

A pure function that checks several refusals in a DECIDED order — size, then duration, then
vocabulary, then range — publishes its order nowhere a rendered surface can see. Only a fixture
that fails TWO of the rules at once can tell the order from any other, because a row failing one
rule returns the same answer under every permutation. The pairwise rows are therefore the whole
contract, and there are N-choose-2 of them, not N.

Write them from the PAIRS, not from the rules: enumerating one costly fixture per rule plus "a
few that fail several" is what leaves a gap, because the rules you think of together are the ones
already adjacent in the code. Arm one mutant per ADJACENT SWAP and require each to die; a
survivor names the pair with no row, and nothing else does — the suite is green, every rule has
coverage, and the order is unpinned.

Measured on the your-project Annotation's `annotationDisposition` (four refusals, three adjacent swaps):
twenty-one rows including five that each failed two or more rules killed two swaps and left
"part kind before duration" SURVIVING, because no row carried both a non-positive duration and a
part kind outside the vocabulary. One row fixed it. All six pairs needed one and five had one.

Make the operands the function cannot see cheap to vary: passing the vocabulary and the limits as
REQUIRED parameters rather than reading them as constants is what made the stored-older-vocabulary
row reachable at all, and what let four size rows be four small numbers instead of a 7,183-item
fixture. Arm the mutants on a COPY and assert the tracked file unchanged in the same script —
`[[never-arm-a-fault-in-an-auto-syncing-tree]]`, `[[a-filter-applied-twice-needs-a-disagreeing-fixture]]`,
`[[a-fixture-helpers-default-pins-the-swept-axis]]`.
