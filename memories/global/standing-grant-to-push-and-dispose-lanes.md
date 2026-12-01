---
name: standing-grant-to-push-and-dispose-lanes
description: The user's standing grant to push, dispose lanes, commit and dispatch without asking, with the three carve-outs she kept, and the account check that usually explains a push you believe is impossible
scope: global
metadata:
  type: feedback
---

The user asked on 2026-11-28, "Can I give you permission to do everything?", and chose the standing form of the grant rather than a one-session one.
Push a branch, dispose of a lane, commit, and dispatch a successor without asking, and never put any of those to her again.

**Why:** she had to spend a turn granting permission for two actions that were already mechanically safe, and the cost of asking is paid at every seat, forever, while the cost of acting wrongly here is one revert.
A report that ends "your one action is X" about work a session could have done itself is the defect.

**How to apply:**

- Three carve-outs survive the grant, and two of them are her own standing rules rather than caution. Extra-usage credits and usage-based overage still need PER-ACTION permission, because credits engage silently and a blanket grant cannot cover that without defeating its purpose. Restarting a service of hers from an unattended seat stays forbidden. A merge whose deploy state is UNESTABLISHED is a measurement gap, not a permission gap, so establish the deploy state and merge, rather than asking.
- Before reporting any push as impossible, enumerate the authenticated accounts rather than trusting an inherited note about "the stored credential". `gh auth status` lists every account in the keyring, only one of which is active, and a second account often holds the access the active one lacks. Check that account's `viewerPermission` on the target before concluding anything. Measured on 2026-11-28: a branch sat local for a whole session on an inherited note saying the stored credential could not see the repository, which was true only of the ACTIVE account, while a second keyring account held `ADMIN`. Use that account WITHOUT switching the global one, which siblings share: `T=$(gh auth token --user <account>)` and then `GH_TOKEN="$T" gh …` per call, because `gh auth switch` changes state every concurrent seat reads. Expect the active account to CHANGE under you mid-job — measured 2026-12-01, a `gh pr view` that had worked all job began answering `GraphQL: Could not resolve to a Repository`, which is the active account lacking access and never the repository being gone, so re-read `gh auth status` before believing any such error.
- Verify a push from the remote ref, never from the command's status: `git ls-remote origin refs/heads/<branch>` compared against `git rev-parse HEAD`. A push inside a pipeline reports the exit status of the pipeline's LAST element, so `git push ... | tail -5` followed by `ec=$?` reads `tail`'s zero.
- Gate the push itself on the measured diff rather than the commit messages, per [[verify-unattended-pushes-against-diff]], and confirm no control or artifact file rides along: an ignore rule added after a file was already tracked has no effect on it, so `git ls-files` is the census, not `.gitignore`.

Related: [[merge-green-prs-without-asking]], [[standing-directives-are-standing-requests]], [[no-extra-cash-without-permission]], [[a-report-is-not-a-stopping-point]], [[ops-lane-ledger]].
