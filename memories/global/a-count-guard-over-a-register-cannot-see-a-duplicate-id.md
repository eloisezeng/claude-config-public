---
name: a-count-guard-over-a-register-cannot-see-a-duplicate-id
description: A completeness guard that counts a register's entries passes on two entries sharing one identifier, and two branches each appending the next free number merge cleanly into exactly that state
scope: global
metadata:
  type: feedback
---

A register whose entries carry hand-assigned identifiers (`F-22`, `R-451`, a migration number, a
ruling id) is normally guarded by a COUNT: the generator asserts that every entry reached the
corpus, or that the register holds N entries. That guard cannot see a DUPLICATE. Two entries
sharing one identifier count as two, so the assertion passes while the identifier stops naming one
thing.

This is the state two branches reach BY CONSTRUCTION. Each branch reads the register, takes the
next free number, and appends at the end. Git merges two appends at the end of a list cleanly,
with no conflict and no diff line to notice, and the count check then passes at the merged total.
Measured 2026-11-30 in your-extension-project: `main` and a feature branch had each appended an `F-22`, and the merge
was clean; the duplicate was visible only by grepping the identifier and counting the hits.

**How to apply:** when you append a numbered entry to a shared register, re-read the register's
identifiers AFTER every merge, not only when you first choose the number, and renumber yours if
the number was taken while you worked — renumbering means moving every CITATION of it too, which
is a separate census (`git grep -n '<id>'`), because a citation left behind now points at
somebody else's decision. Make the guard assert UNIQUENESS of the identifier set and not only its
size, since a size assertion is satisfied by every duplicate. Expect the renumber to be invisible
to the typecheck and to the tests: the identifier is a string in a comment or a table, so nothing
but the explicit grep will name the sites.

See also [[two-branches-adding-a-numbered-document-merge-cleanly]] for the same shape at file
granularity, [[a-count-only-assertion-cannot-name-what-is-missing]] for the other direction of a
count's blindness, and [[a-guard-must-be-satisfiable-not-just-failable]].
