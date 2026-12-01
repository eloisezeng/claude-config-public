---
name: a-clean-merge-of-a-generated-file-skips-its-generator
description: a big generated file merges line-by-line instead of conflicting, so nothing forces a regeneration and the spliced result may be a state the generator cannot produce
metadata:
  type: feedback
scope: global
---

For a GENERATED artifact, a CLEAN merge is more dangerous than a conflicted one: a conflict forces
you to regenerate, while silence does not. Both sides edited `public/data.js`, but at 71,386 lines
git spliced them line-by-line because the two edits sat far apart — and **a line-merge of generated
output has no reason to equal what the generator emits.** Nothing in a clean merge checks that the
splice is a state the generator can produce at all.

So after any merge touching a generator's INPUTS, regenerate and compare hashes even when git
reported no conflict — the absence of a conflict is not evidence. Measured: the splice came out
byte-identical (`ae7a6c45…` both ways) only because one side's edits landed in the requirements
region and the other's in the courses region; that is a coincidence of one diff, never a property
of merging, so do not bank it for the next rebase.

The same shape defeats an INHERITED "the battery still holds" argument: hash-identity on the few
files you remember is not identity of the guard's whole POPULATION, and a mutant's verdict is the
guard's entire exit code. 24 population files moved under three byte-identical primary inputs, any
one of which could flip a verdict or make every mutant read killed vacuously — see
[[a-mutant-must-arm-where-the-consumer-reads]] and [[merge-clean-is-not-merge-correct]].
