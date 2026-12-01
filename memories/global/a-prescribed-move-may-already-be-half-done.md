---
name: a-prescribed-move-may-already-be-half-done
description: A brief prescribing "move X from A to B" is a hypothesis about B — grep B first, because a half-landed change leaves X in BOTH places and the real repair is a DELETION, and because moving a declaration into the migrator changes its order against every table rebuild
scope: global
metadata:
  type: feedback
---

A brief that prescribes a REMEDY has usually diagnosed the cause from A alone.
"Move `idx_ledger_domain_type` out of `schema.sql` and into `migrate.ts`, exactly as the arc did for
its sibling" named the right cause and the right destination, and the destination already held it:
`migrate.ts` created the index behind a live `hasColumns && indexMissing` predicate 300 lines away.
The defect was the DUPLICATE, and the repair was deleting one declaration, not moving it.
Had I followed the instruction literally I would have added a second copy to the migrator and left
the crashing declaration in place, with the tests going green either way because the migrator's copy
is the one that runs last.

So grep the DESTINATION before you move anything, and read a brief's remedy as a claim about a file
it may not have opened.
A half-landed change is the normal shape here, because the arc that learned this lesson for one
symbol usually implements the fix for the next one and forgets to retract the declaration.
The tell is a comment: the paragraph forbidding exactly what you are looking at sits four lines
above it, written by the arc that already paid for the knowledge.

**The companion fact, which is the half a deletion makes live.**
Moving a declaration out of the one-shot schema file and into the migrator changes its ORDER against
every table REBUILD, and a rebuild DROPs the table with all its indexes.
A migrator leg that runs before a rebuild leaves the index gone with nothing to put it back, and the
`INDEXED BY` that names it then fails to resolve at runtime on every migrated database while a fresh
boot stays green.
That is not inferable from the diff, so RE-MEASURE presence after each rebuild path rather than
re-reading the count: the two fixtures that pinned a seven-member index census answered the question
for me once the eighth member's producer changed (measured 2026-11-24: present in both the
rebuild-fires and rebuild-does-not-fire shapes, so the gate runs after the rebuild in both).

Related: [[a-codebase-may-have-rejected-your-fix-in-writing]] ·
[[an-alter-added-column-is-undone-by-a-declared-ddl-rebuild]] ·
[[a-new-first-guard-retires-the-old-ones-coverage]]
