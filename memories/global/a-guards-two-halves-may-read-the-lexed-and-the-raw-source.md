---
name: a-guards-two-halves-may-read-the-lexed-and-the-raw-source
description: One guard file can hold two rules over two different artifacts, so a comment is an occurrence for one half and invisible to the other
metadata:
  type: feedback
scope: global
---

A census guard that strips comments and strings before matching reads as "comments do not count here".
That is a property of ONE rule in the file, not of the file.
Measured 2026-11-23 in `web/lib/__tests__/objectUrlOwner.test.ts`: its mint census lexes the source and blanks every comment, while its IMPORT census in the same `describe` tests the RAW text — so a comment naming the forbidden factory makes the second half fire while the first cannot see it.

**Why:** the two halves are answering different questions. "Is this mint owned?" is about executable code, so comments are noise. "Has this file reached the owner by hand?" is about the MIGRATION, and a file that still mentions the factory is exactly the half-done state the rule exists to refuse — a comment is evidence there, not noise.

**How to apply:** before writing prose into a file a guard quantifies over, read WHICH artifact each of that guard's assertions consumes, and assert the guard's own rule in your edit script as a post-condition over the result.
Two refusals before any write, both on my own new comment, cost nothing; the same two reaching a commit would have read as the fix not working.
Name the asymmetry in the file you edit, because the next reader will otherwise delete the comment-level care as pedantry.

Related: `[[a-mention-is-not-a-property]]` is the opposite direction — a guard that tests for a MENTION and passes on the half-done fix.
