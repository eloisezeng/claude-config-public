---
name: a-branch-push-can-land-on-main-under-push-default-upstream
description: With push.default=upstream, `git push origin <branch>` pushes to the branch's UPSTREAM ref, ignoring the branch name on the command line, so a branch push lands on main
metadata:
  type: feedback
  scope: global
---

Naming a branch on a `git push` command line does not name the DESTINATION.
Under `push.default = upstream` — a per-repository config nothing in a push's output announces — `git push origin <branch>` pushes the current branch to its configured UPSTREAM ref, and the branch name on the command line selects only the source.
A worktree made with `git worktree add -b <branch> <path> origin/main` tracks `origin/main`, so the two together send a feature branch straight onto `main`, and `-u` then re-points tracking at `origin/main` so the next push repeats it.

**Why:** measured 2026-11-22 in your-web-app-2026. A handoff said in writing "set its upstream to that branch, NOT origin/main", I passed `scripts/push.sh -u origin claude/playwright-165-firefox`, and the push printed `7c25821..ee27772  claude/playwright-165-firefox -> main`. `git ls-remote origin` then showed only `refs/heads/main`: the branch ref was never created. The same trap had put that repository's previous commit on main hours earlier, so it reads as a house style rather than as a defect, and a wrapper script that forwards arguments to `git push` cannot protect against it.

**How to apply:** push a branch by writing the destination explicitly — `git push origin HEAD:refs/heads/<branch>` (through the repo's wrapper where one exists) — and READ THE ARROW in the output before relying on the push, because the arrow is the only place the real destination appears. Before any push whose landing place matters, `git config --get push.default` and `git config --get branch.<name>.merge` answer it in advance. When the landing is wrong and the branch is a protected or auto-deploying one, do not rewrite it: check what the landing actually carried (the pre-push hook's checks, the posted status, the base being current) and say plainly where it went. Related: [[a-branchs-upstream-resolves-through-the-fetch-refspec]], [[merge-green-prs-without-asking]].
