---
name: a-done-check-runs-in-the-dispatch-directory
description: a handoff's done-check runs from the DISPATCH directory, not the worktree the work was done in, so one that reads a working tree measures somebody else's state and one that builds writes into it
metadata:
  type: feedback
scope: global
---

`handoff.sh --close <lane> completed` runs the handoff's `done-check:` line **from the directory the
seat was dispatched in**, which for a worktree-isolated seat is the shared checkout rather than the
tree the work was done in. A check written while standing in the worktree therefore runs somewhere
else, and two ordinary-looking clauses go wrong there:

- A clause that reads a WORKING TREE (`./run-tests.sh`, `git diff --quiet -- <file>`, `grep -q x
  lib/y.js`) measures whatever state that other checkout happens to be in — behind the remote, dirty
  with somebody's half-finished work, or on another branch.
- A clause that BUILDS (`node build.mjs`, a formatter, a codegen step) writes into that checkout as a
  side effect of a check, which is a mutation nobody asked for.

Write the check against REFS AND OBJECTS instead, which is also what "done" usually means — the work
is on the default branch:

    git fetch origin main -q && git cat-file -e origin/main:<path> && \
      git show origin/main:<generated file> | grep -q <symbol>

That reads no working tree, so it gives the same answer from any directory sharing the repository's
`.git`, and it changes nothing but a remote-tracking ref. The suites are not skipped by this: they
run on the merged tree before the merge, and the run's result goes in the handoff as a recorded fact.

Run the line yourself before `--close`, and run a CONTROL that forces it to fail — an absent path, or
the same grep against the file as it was before the change — because a check whose positive side is
unproven is indistinguishable from unfinished work, and one that cannot fail is an absent check
rather than a cheap one.
