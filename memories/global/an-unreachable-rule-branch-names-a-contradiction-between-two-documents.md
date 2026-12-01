---
name: an-unreachable-rule-branch-names-a-contradiction-between-two-documents
description: A shared rule carrying an answer no real path can reach is not dead code to delete — it is the one detector for two documents giving opposite answers for one case, because each side is internally consistent and the suite pins the losing one
scope: global
metadata:
  type: feedback
---

Two documents can give opposite answers for one case, and the code implements one of them.
Nothing is red: the implemented side is internally consistent, and the test suite PINS it, so the suite is evidence for whichever side happened to be written first.
Neither a typecheck, nor a review starting from either document, nor any passing test can see the disagreement.

**What sees it is a shared rule with a branch no real path can reach.**
Measured in your-extension-project: `rules.schemaCompatibility` answered `"ignore the column"` only for a disk AHEAD of the release, and `openStore` THREW for exactly that disk, so that answer was unreachable through the one boot path the product has.
An unreachable branch in a shared rule reads as dead code, and the instinct is to delete it; it is in fact a measurement that one of the rule's callers refuses the input the branch exists for, and the branch is the newer decision the caller has not caught up with.

So when a branch looks unreachable, ask which document asked for it before deleting it, and ask what refuses its input.
The answer names the contradiction and usually names the winner too: the branch is there because somebody wrote the newer requirement and implemented its ROW level, while the FILE level still implemented the older one.

Three things the repair owes, and none of them is optional:

- **The losing document is corrected in the SAME change**, naming what superseded it. A code fix with the old sentence still standing reopens the question from the other side, and the next reader has no way to tell which artifact is current.
- **Every test pinning the removed behaviour is proved to read a DIFFERENT value under the old code**, by importing the old copy of the module and running it. A rewritten assertion that merely passes now is a test written from the fix's own reading. Where the old code THREW, say so plainly: the new assertions read nothing at all, because the function never returned.
- **The removed answer comes OUT of the union**, not left in place unreachable. Deleting a member is what makes the compiler name every site that read it; a word with no input reads green for ever. Pin the other direction too, or "it now serves X" gets read as "it serves anything" — name what the path still refuses and assert it.

Beware the remedy that replaces one universal with another.
The losing document usually refused a whole CLASS, and the winner's promise is about the releases this code ships rather than a property of any file it meets, so the replacement has to say what it does with the input neither document covers.
A ceiling invented at that point ("at most N ahead") is a number nothing computes, and it fails OPEN the first time reality passes it; what makes the case safe is the finer-grained judgement the winning requirement already demands somewhere else.

