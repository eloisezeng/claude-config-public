---
name: a-stale-active-account-turns-a-gate-into-unknown
description: gh can report one account as active while the API authenticates as another, so a private repo answers "not found" and a fail-closed gate reads UNKNOWN forever
metadata:
  type: reference
scope: global
---

`gh auth status` can name account A as active while `gh api` actually authenticates as account B.
On a PRIVATE repository B's lack of access answers **`404 Not Found`** or
`Could not resolve to a Repository`, which is byte-identical to the repository not existing — so
every fail-closed gate built on `gh` reads its signal as **UNKNOWN**, which is a refusal, not a pass.
Settle it with `gh api graphql -f query='{viewer{login}}'`, which names the account actually used, and
with `viewerPermission` per account; never read a NOT_FOUND here as "no access exists".

**Why:** measured 2026-12-01 on `your-org/your-university_scheduler`. `gh auth status` listed `your-org`
as `Active account: true`, while `{viewer{login}}` answered `your-org`. Consequences, in order:
`gh pr create` died with `Could not resolve to a Repository`; then
`scripts/deploy-freeze.sh status` — whose whole job is to say whether production may be restarted —
exited **2** with `could not read DEPLOY_FREEZE: variable DEPLOY_FREEZE was not found`, which blocked
the merge. The variable was fine: a bare `gh variable list` answered `HTTP 404`, and the same call
with `GH_TOKEN="$(gh auth token --user your-org)"` answered `DEPLOY_FREEZE  CLEAR`. Measured
`viewerPermission`: `your-org` = ADMIN, `your-org` = NOT_FOUND. A seat that read that UNKNOWN
as a freeze would wait forever; a seat that read it as "no freeze is set" would be doing the thing
the gate exists to prevent.

**How to apply:** repair the CAUSE rather than routing around it — `gh auth switch --user <A>` makes a
bare `{viewer{login}}` answer A, and every later seat on that machine inherits the repair; without it
the freeze gate returns UNKNOWN forever and blocks every merge. Take the verdict from the gate
SCRIPT'S OWN classifier after the repair, never from a second reading of your own. For one-off calls
`GH_TOKEN="$(gh auth token --user <A>)"` works and changes no global state; `ci-green.sh` takes
`CI_GREEN_GH_USER`. Related: [[gh-setup-git-answers-with-the-active-account]] (the git credential
helper, a different layer), [[git-push-auth-is-osxkeychain-not-gh]] (pushes ignore `gh` entirely),
[[standing-grant-to-push-and-dispose-lanes]] (a "blocked" push is usually the inactive account), and
[[a-gate-may-not-read-its-verdict-from-the-gated-party]].
