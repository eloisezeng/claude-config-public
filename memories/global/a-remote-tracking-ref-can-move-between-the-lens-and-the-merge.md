---
name: a-remote-tracking-ref-can-move-between-the-lens-and-the-merge
description: In a shared-`.git` worktree a sibling's fetch moves YOUR `origin/main` with no act of yours, so a merge-interaction lens run against the ref you read can be a lens on a different commit than the one that merged — re-run the lens against what ACTUALLY merged, measured from the merge's own range
metadata:
  type: feedback
scope: global
---

`origin/main` is not your ref. In a repository with linked worktrees, every seat shares one `.git`,
so any sibling's `git fetch` advances `refs/remotes/origin/main` in your worktree too, with no
command of yours in between and nothing in `git status` to show it.

That turns the merge-interaction lens into a measurement of the wrong commit. The lens is the step
that answers "does my branch name a symbol the other side deleted, or restore a call the other side
changed?", and it is run BEFORE the merge, on the incoming side you read. If the ref advances in the
seconds between, the merge takes the new tip and the lens described the old one.

Measured 2026-11-30 on `your-org/your-extension-project`, seat 2b, in `.claude/worktrees/`:

- `git fetch origin main` then `git log --oneline HEAD..origin/main` read **3 commits**, and
  `git diff --name-only HEAD...origin/main` read **4 files**. The lens was run against those four.
- `git merge origin/main`, issued seconds later, brought **7 commits and 31 files**. `origin/main`
  had moved from `21a9dc0` to `50ddea3` because a sibling seat fetched.

**The repair is to derive the lens's subject from the MERGE, never from the pre-merge read.** After
merging, `git log --oneline <old-head>..HEAD` and `git diff --name-only <old-head>..HEAD` name
exactly what arrived, and `git merge-base --is-ancestor origin/main HEAD` plus
`git rev-list --left-right --count origin/main...HEAD` say whether you now carry all of it. Then run
the lens over that set and read the interaction points back out of the merged file rather than
predicting them.

The interaction in this instance was real and the merge resolved it correctly, which is the reason
the check matters rather than a reason to skip it: my side had changed `refusedBody`'s signature so
a `body.too_large` refusal built with no ceiling throws, and the incoming `publish.ts` still carried
the old two-argument call at its line 29 while adding 23 lines elsewhere in the same file. Git kept
my line and the other side's additions. Confirming that took one `grep` of the merged file plus a
census of every call site, which is cheap; predicting it from the pre-merge read would have been a
prediction about a commit that never merged.

Two consequences worth carrying:

- **A pre-merge count of incoming commits or files is stale the moment it is printed**, so never put
  one in a handoff or a pull request body as a fact about what merged. Quote the post-merge range.
- **Exit status discipline is what caught it here.** The merge was run as
  `git merge origin/main 2>&1 | tail -20`, so the `MERGE_EXIT=$?` on the next line reported `tail`'s
  status, not the merge's. Reading the diffstat rather than trusting that number is what exposed the
  31 files against the expected 4. See [[a-control-must-match-the-probes-shape]].

Related: [[merge-clean-is-not-merge-correct]] is the rule this serves —
[[a-review-snapshot-is-not-insulated-from-a-sibling-git-op]] is the same shared-`.git` mechanism
seen through `git status` instead of through a remote-tracking ref.
