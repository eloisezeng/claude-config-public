---
name: the-repo-root-is-another-sessions-checkout
description: On a machine running parallel worktrees, the repository ROOT is just another checkout and can be far behind your branch, so reading source from it reads a sibling's tree and reads as the handoff being wrong
metadata:
  type: feedback
scope: global
---

On a machine where sessions work in `git worktree`s, the repository ROOT is not "the code" — it is
one more checkout, on whatever branch and at whatever commit the session that owns it left it.
Reading source from the root while standing in a worktree therefore reads somebody else's tree.

Measured 2026-11-30 in `your-extension-project`: the root was on `main` at a commit **31 commits behind
`origin/main`**, and a tool file the inherited handoff named (`tools/prove-dead-control.sh`) did not
exist there at all. The costly reading is not "my path was wrong" — it is **"the handoff I inherited
is describing a file that does not exist, so its account must be stale"**, which sends you
re-deriving work that is already merged.

**How to apply.** Read and grep with paths under your own worktree, every time, and read a
"no such file" about an inherited artifact as a question about WHICH TREE you are in before it is a
question about the artifact. Settle it with one command — `git rev-list --left-right --count
origin/main...HEAD` from each candidate directory, plus `git worktree list`, which prints every
checkout and its head side by side.

**The reassurance that is not one.** A `git diff --stat <stale> HEAD -- <path>` run to check "did
what I read actually move?" resolves its pathspec against the CURRENT DIRECTORY, so running it from
inside `examples/exercise` with a repo-relative pathspec matched nothing and printed an empty diff
for four files — which reads exactly like "they are identical". Two of them differed, one by 498
insertions. Prefix the pathspec with `:/` (`-- :/examples/exercise/...`) or run from the repo root,
and distrust an empty diff that arrives as good news — `[[a-git-pathspec-resolves-against-cwd]]`,
`[[a-done-check-runs-in-the-dispatch-directory]]`, `[[an-approval-tool-records-the-tree-you-are-standing-in]]`.
