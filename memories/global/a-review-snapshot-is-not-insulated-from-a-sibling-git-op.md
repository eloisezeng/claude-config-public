---
name: a-review-snapshot-is-not-insulated-from-a-sibling-git-op
description: A pinned review snapshot is insulated from your files' CONTENT, not from a git operation anywhere in the repository — the tree-moved check reads `git status`, which a shared `.git` moves in every linked worktree at once, so freeze the REPOSITORY while a lens reads, not just the files under review
metadata:
  type: feedback
  scope: global
---

A review snapshot pinned to a SHA (`loop.py snapshot`, a detached worktree, any frozen copy) is
insulated from your files' **content**. It is not insulated from a **git operation** anywhere in the
same repository.

The tree-moved check reads `git status` as well as HEAD, and a shared `.git` directory means one
`git merge`, `checkout`, `add` or `commit` in ANY linked worktree moves status in all of them at
once. So the quarantine fires with **HEAD unchanged and the content hash unchanged** — which reads
like a harness bug rather than like the thing you just did.

**Measured 2026-11-02:** two of three parallel review lenses quarantined `TREE MOVED` from one
`git merge origin/main` run in a sibling worktree, both reporting
`HEAD a13f3ec7f9f3→a13f3ec7f9f3, content/status changed`. Each child exited 0 with its verdict
written on the first attempt, so **nothing was lost but the provenance label** — the findings were
complete and about the range they named.

Two consequences:

- **Freeze the repository, not your own files.** The standing rule "do not edit the reviewed
  artifact while a lens is reading" is too narrow: it reads as a rule about files, and the merge that
  broke this touched no file under review. Run NO git operation at all, including a commit of an
  unrelated document, until the last lens has exited.
- **A quarantined envelope is a statement about PROVENANCE, never about the verdict's content.**
  Read it. Every finding in it has to be reproduced by hand before you act on it anyway, so a
  provenance doubt changes nothing about what you owe each claim. Re-running the lens buys the
  label and pays for the round twice.

Related: [[a-panel-fix-quarantines-the-lenses-still-reading]] is the same mechanism reached by the
obvious route (editing the artifact); this is the non-obvious route, where the trigger is a git
operation on files the lens never reads.
