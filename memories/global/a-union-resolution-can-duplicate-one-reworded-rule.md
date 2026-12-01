---
name: a-union-resolution-can-duplicate-one-reworded-rule
description: In a rules file two machines both edit, a conflict is usually ONE line each side REWORDED, not two additions — a union of lines then ships one rule twice, and equal byte lengths are the tell
scope: global
metadata:
  type: feedback
---

A store both machines append to teaches you to expect ADDITIONS, so a conflict in it reads as two new entries and "resolve as a union, never `--ours`/`--theirs`" reads as the obvious instruction.
It is often not that at all: it is ONE entry that each side rewrote, and a union of LINES then ships one rule twice — exactly the duplication the store's own dedupe exists to prevent.

The tell is a byte length.
When both machines were cutting that line to a shared per-entry cap, each stops just under it, so the two versions come out at the SAME length: measured 2026-11-20 in `claude-config`, both sides 695 B against a base of 868 B, under a `directive_max_bytes` ratchet of 700 that was identical on both sides and already saturated at 700/700.
Two numbers agreeing exactly about one artifact is a defect signal before it is a coincidence — see [[surprising-result-check-metric-identity]].

**Why:** the cap is the binding constraint, and it has room for only one of the two wordings.
A union of lines is not merely untidy; the file's readers then see one rule twice, and whichever guard enforces the cap reddens on the doubled entry rather than on the real question.

**How to apply:** classify every hunk by SHAPE before resolving.
Count the entry's identity — its slug, id or key — on each side AND in the BASE (`git merge-tree --write-tree A B`, then `git cat-file -p <tree>:<file>`, and `git cat-file -p <stage-blob>`): one occurrence in all three means a REWORD, two different identities means two additions.
For a reword, resolve to one line that carries every INSTRUCTION either side kept, under the cap, and say in the commit which clause you dropped and why — a clause only one side kept is the thing a union is actually for, and an adjective pair is cheaper to lose than a verb.
Then assert both directions mechanically: every non-blank line present on either side is present VERBATIM in the merged file except the reworded one, and ZERO identities are missing from either side (measured: 208 slugs merged, 0 lost each way).
A handoff's "expect both sides to have added lines" is a PREDECESSOR's prediction about a hunk it never opened — see [[an-inherited-environment-fact-is-a-stale-measurement]] — so re-measure before you follow it, and fix the premise in the same change.
Related: [[merge-clean-is-not-merge-correct]], [[counting-a-set-is-not-classifying-it]], [[measure-what-reaches-context-not-disk]], [[a-ratchet-lands-into-a-tree-that-kept-growing]].
