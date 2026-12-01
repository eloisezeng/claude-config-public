---
name: merged-is-not-live-where-the-deploy-is-manual
description: where merging deploys nothing, "it is live now, your one action is X" is a claim about a RUNNING PROCESS — date the process against the feature's first commit and the consumer checkout against the remote before handing the action forward
metadata:
  type: feedback
scope: global
---

Where a merge triggers no deploy, **merged** and **live** are two facts separated by a restart somebody has to perform, and an inherited "tell her it is live, her one action is X" is a PREDICTION about her machine that nothing in the handoff measured.
Three cheap measurements settle it, and all three are about artifacts rather than branches:

1. **Date the running process against the feature.** `ps -eo pid,lstart,command` gives the start time; `git log --format='%h %ad %s' --date=iso <ref> --reverse -- <the feature's file>` gives the first commit's date. A process that started BEFORE the feature's first commit cannot be running it, and `--reload` absent from its argv means no edit on disk will reach it either (measured: `uvicorn app.main:app` up since 13:52:42 against a first saved-song commit at 16:49:17 the same day — two hours fifty-seven minutes).
2. **Date the consumer CHECKOUT against the remote.** `git rev-list --left-right --count origin/main...HEAD` read `35 0` in the directory that process runs from, so the code was not even on its disk. A worktree being current says nothing about the checkout the service runs in; they are different trees sharing one `.git`.
3. **Check the feature's own runtime preconditions on THAT machine**, which is where a `0%` share shows up: the directory it writes under, the env keys that would switch it off, and the output folder's absence as the control that nothing has run yet.

Then hand the action forward in ITS REAL ORDER — pull, restart, do the thing — and say plainly what happens if she skips the restart, which is that the feature silently does nothing and prints no line.
**Do not restart her service yourself from an unattended seat**: it is a process on the workstation she is sitting at, a restart kills whatever is in flight, and "merge and report" never included it.
