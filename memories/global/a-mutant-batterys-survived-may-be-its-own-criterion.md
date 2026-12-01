---
name: a-mutant-batterys-survived-may-be-its-own-criterion
description: A SURVIVED verdict can come from the battery's kill criterion or its shell escaping rather than from a weak test, and the partial-flip row names a real gap
metadata:
  type: feedback
scope: global
---

A hand-rolled mutation battery reports SURVIVED for three different reasons, and only one of them is about the test.
Diagnose in this order before you go looking for a weak assertion.

**The criterion may be stronger than the subject's own failure condition.**
A test fails on ONE failing assertion, so a row that demands every pin in a class flip is asserting a stronger property than the test does, and it prints SURVIVED for a mutant the suite would have reddened on.
Make the criterion the subject's own: `n >= 1` flipped assertion, and print the count beside it so the strength stays visible.
Measured: a 14-mutant battery read `2 MUTANT(S) SURVIVED` under an all-pins criterion and ALL KILLED under the right one, with no change to the test.

**Read the partial row's DETAIL before relaxing anything, because it names a real gap.**
A row flipping 1 of 2 pins says precisely which pin cannot observe the mutation.
Both of mine were cards reached by their TERM while I had pinned only their GLOSS, so no gloss-only pin could ever see the widening — a genuine coverage hole that the over-strict criterion is what surfaced.
Fix the hole (pin the bare term), THEN correct the criterion; doing it the other way round hides the hole behind a green battery.

**A mutant armed through nested shell quoting is misarmed, and the tell is a backslash.**
`node -e '...'` doubles every escape, so a payload written `"alcohol\\\\w*"` arms as a literal backslash and matches nothing.
The signature is unmistakable once you look for it: every mutant whose payload contained a backslash survived and every backslash-free one killed.
Write the battery to a FILE with an absolute import specifier instead, and assert `armed` per row by comparing the mutated source to the original — a row that cannot prove it changed the source proves nothing about the test.

Related: [[a-mutant-must-arm-where-the-consumer-reads]], [[a-surviving-mutant-may-mean-the-property-is-unobservable]], [[a-substring-rewrite-can-redirect-a-mutant-to-the-original]].
