---
name: a-union-keyed-registry-makes-every-widening-a-demand-for-code
description: A total mapped type over a union makes widening that union impossible without an implementation per member, so widening a FORMAT vocabulary means splitting what a document may NAME from what this build can DO, and the split opens one new reachable state that must be refused by name
scope: global
metadata:
  type: feedback
---

A registry typed `{ [K in Kind]: Module<K> }` is a promise that every member of `Kind` has an
implementation, and the compiler enforces it at exactly one place. That is excellent while `Kind`
is the set of things you have built. It becomes a trap the moment `Kind` is also the set of things
a DOCUMENT may name, because the two sets have different owners and move at different times: a
format vocabulary is widened by one commit, and the modules are built by several later ones.

So widening the vocabulary with the registry still keyed on it forces a false choice — ship a
placeholder module per new member, in a commit that does not own those files, or do not widen.
**Split the two sets instead:** the union stays the vocabulary a document may NAME, and a written
subset (`IMPLEMENTED_*`) is what this build can DO, with the mapped type keyed on the subset. Write
the subset out rather than deriving it by subtraction, so adding a member to it is a compile error
at the one call site that must gain an entry.

**The split's whole cost is one new reachable state, and it is the only thing to get right.**
Before the widening, the index over the registry was TOTAL and could not miss. After it, a document
the validator ACCEPTS can name a member this build has no module for, and the index is `undefined`.
Left alone, that surfaces as a loud failure naming nothing the person can act on — measured
2026-11-28: `apply failed and was rolled back: Cannot read properties of undefined (reading
'place')` for a Template naming a Building Block whose module three later items create. Refuse it
at the index site, by NAME, with a sentence that says what the person can do ("this your-extension-project has no
`count_blocks` Building Block: the Template needs a newer your-extension-project"), and keep the existing outcome:
nothing was placed, so the page is as it was and only the CAUSE differs.

Owe that refusal an OUTCOME pair rather than a structural assertion — one test placing an
implemented member, one asserting the refusal's sentence AND that the member placed before it was
rolled back — and a mutant: deleting the guard must leave exactly one named test failing. A test
that only asserts the subset is a subset of the union passes whether the guard exists or not.

The sibling trap is the same shape one layer down: per-member settings or fixtures typed over the
union need re-keying onto the subset in the same commit, and the compiler names each one.

This is [[encode-the-invariant-in-the-shape-not-another-guard]] applied to a set that two parties
own, and the refusal half is [[a-shared-choke-point-cannot-carry-a-bare-refusal]].
