---
name: a-completion-gate-on-commit-ancestry-cannot-see-a-rebased-landing
description: A done-check asking "is this branch head an ancestor of main?" fails forever once the work lands by rebase or cherry-pick, and that failure is byte-identical to the work never happening — settle it by CONTENT before acting
scope: global
metadata:
  type: feedback
---

A completion gate written as `git merge-base --is-ancestor "$head" origin/main` tests COMMIT
IDENTITY, never content. Work that landed on the target by a rebase, a cherry-pick, a squash merge,
or a hand-applied patch is fully present and the gate still refuses, because the SHA it was told to
look for no longer exists on that side. The refusal reads exactly like "this work was never done",
which is the expensive part: the obvious repair is to merge the stranded branch, and that
manufactures an empty merge commit, or — where the branch is behind — a redeploy that ships nothing.

**Settle it by content before you act on the refusal.** Merge the target into the branch in a
throwaway step and diff: `git diff --name-only origin/main HEAD | wc -l` returning **0** proves the
target already carries everything the branch has. Confirm by hashing the actual file on both sides
(`git show origin/main:<path> | sha256sum` against `git show <branch>:<path> | sha256sum`), and find
the landing by message (`git log --oneline origin/main -- <path>`), which shows the same commit
subjects under different SHAs. Then RESET the branch back to where it was, so your measurement
leaves no artificial commit behind.

Where the content is already there, **do not merge and do not redeploy**. Point the check at a
subject that actually landed — these checks are usually parameterized for exactly this
(`your-web-app_BRANCH=<sha-on-main>`) — and record in the lane why the default is unsatisfiable, because
the next session inherits the same refusal and the same wrong first move.

Measured 2026-11-19 (your-web-app): a lane's declared done-check refused with
`NOT MERGED — 8ce3b05 (phone-polish-2026-11-18) is not an ancestor of origin/main`. The branch held
four commits, all documentation, all one file. `main` carried the same four subjects under
`d0d4a59`, `a9dc6b9`, `83dc903`, `95f23c5`, and the file's sha256 was identical on both sides
(`7c992a49af34a329`), so the diff against the merged branch was zero files. Merging would have added
nothing and the redeploy I had already written down as the plan would have restarted production for
a documentation-only change.

Related: [[a-declared-gate-command-may-never-have-been-run]] ·
[[verify-claims-against-artifacts]] · [[close-the-reviewed-head-gate-by-measuring-identity]]
