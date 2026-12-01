---
name: a-self-updating-script-cannot-fence-its-own-rollout
description: a mitigation shipped INSIDE the thing it mitigates is absent on the rollout that introduces it — the running process holds the pre-update bytes, so the first deploy is the unprotected one
metadata:
  type: feedback
scope: global
---
A guard, fence, ordering rule or kill-switch delivered BY the process it governs does not cover its own delivery.
Where the update path is "re-run the script" and the script pulls its own new version mid-run, the running interpreter keeps the inode it opened — git replaces a modified file by rename — so the invocation that installs the fence executes the pre-fence code, start to finish.
The same shape covers a migration that ships in the image whose boot it is supposed to order, a hook installed by the run it is meant to intercept, and a config rewritten by the daemon that already read it.

Three things follow, and the third is the one that gets skipped:

1. **The introducing rollout needs a HUMAN step**, stated as a requirement in the artifact the operator actually reads, not in the plan: a one-time manual stop, a maintenance window, a hand-run migration. From the second rollout onward the mechanism holds with nobody involved.
2. **Where the fence sits decides what it costs.** Moving it earlier to cover the first run (stopping before the pull and the build, rather than beside the restart) buys that one rollout and bills every later one for the whole build. Keep it adjacent to the step it fences and pay the first window manually.
3. **Say in writing what no in-tree check can assert.** Every test reads the copy in the tree, which is the copy the NEXT run executes; the copy a PAST run executed existed only as an open file descriptor on a machine the repository cannot see. A structural assertion about the script is therefore a property of the artifact and never evidence about a deploy that already happened, and a plan that does not say so reads as though it had been verified.

**Why:** measured 2026-11-21 on `deploy/provision.sh` (a private project). Its own header says re-running it IS the update path; `git pull --ff-only` is at line 115 and `systemctl restart` of its two services at line 361, one invocation. A plan proposing a stop-before-start fence to close an analyzer-new/web-old write window claimed in writing that "the first rollout has no hazard at all". The hazard was reachable and permanent: the old web's field-by-field cache allowlist drops a field it does not name, and the upsert's `WHERE NOT (method='capture' AND EXCLUDED.method='tap-tempo')` guard can leave that row unreplaced for ever. A reviewer filed it CRITICAL; the plan had already passed its own author twice. Also measured there: `systemctl enable --now` is a START, so a fence placed one statement after it is already too late — enumerate every statement that can start the subject, not just the one named `restart`.
