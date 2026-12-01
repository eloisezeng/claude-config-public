---
name: a-merge-trees-conflict-markers-are-not-in-its-output
description: Grepping `git merge-tree --write-tree`'s STDOUT for `<<<<<<<` reports ZERO for a merge with real conflicts, because its stdout carries a tree sha and stage lines while the markers live inside the blobs it wrote — read its EXIT STATUS (1 = conflicts) and the stage lines, which name the conflicted path before any merge is attempted
metadata:
  type: reference
  scope: global
---

`git merge-tree --write-tree HEAD <theirs>` prints a tree sha, then one `<mode> <blob> <stage>\t<path>` line per unmerged path.
The conflict markers are inside the BLOBS it wrote and never in that output, so `grep -c '^<<<<<<<'` over its stdout answers **0** for a merge that will not merge.
A probe reading that count as "zero conflict hunks" therefore reports a clean merge for a conflicting tree, and it reads as a measurement rather than a guess.

Read instead:

- its **exit status** — 1 when there are conflicts, 0 when there are none (capture `ec=$?` immediately, never off the end of a `;`-joined line);
- its **stage lines** — a path appearing at stages 1, 2 and 3 names exactly which file conflicted, before any merge is attempted;
- the hunks themselves with `git cat-file -p <tree>:<path>`, which is what makes this probe worth having: it needs no worktree, so it answers while another seat holds the tree.

**Why it mattered:** one probe printed `merge-tree exit=1` and a conflict-hunk count of `0` on consecutive lines, and the count was the number that almost got believed.
What it hid was a numbered-constant collision — two branches had each added a schema version 12 to one file — whose resolution rule is `[[two-branches-adding-a-numbered-document-merge-cleanly]]`: the side that LANDED keeps the number, yours is renumbered, and every count or version tripwire the renumbering fires is MOVED with its comment made to name EVERY firing, because each side's comment names only its own and a union keeping one sentence silently retires the other's reason.

A resolved merge still proves nothing about correctness, so run the consumer's own check on the merged tree and read its counts — `[[merge-clean-is-not-merge-correct]]`.
Unlike the symbol-deletion class that memory is about, this class IS predicted by a path intersection (`git diff --name-only HEAD...origin/main` against your own changed paths), so a non-empty intersection is worth acting on before the merge rather than noting as a formality.
