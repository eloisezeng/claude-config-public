---
name: a-queued-check-suite-with-no-runs-is-a-deploy-that-never-started
description: an external deploy app's check suite stuck at queued with ZERO check runs looks identical to an app that simply never reports on push, so only the LIVE ARTIFACT's bytes separate a stuck deploy from a quiet one — prove the live artifact already matches origin/main BEFORE merging into an auto-deploying branch, since a deploy path that silently stops running is invisible to every check-based gate
metadata:
  type: feedback
scope: global
---

A gate list that reads "no deploy in flight" and "every required check green" is built entirely out of check results, and there is a deploy failure mode it cannot see: the deploy app is notified, creates a check suite, and never starts.

What that looks like from the API is a check suite with `status: queued`, `conclusion: null`, and **`latest_check_runs_count: 0`**, whose `created_at` and `updated_at` are the same second hours ago.
It is indistinguishable, field for field, from an app that is simply connected and never reports on that event — which is the normal state of several apps on any repo, so the shape alone proves nothing and reads as background noise.

One reading of one commit is what cannot be separated, and AGE separates it for free: ask the same question of the same app on older commits of known age on the same branch.
An app that reports will have reported on a commit from an hour ago, so a suite that still reads `queued` with `latest_check_runs_count: 0` on a 77-minute-old commit belongs to an app that never starts, and the ambiguity is gone without touching the live artifact at all.
Measured 2026-11-30 on a repository with FOUR such suites — Claude, Fly.io, Cloudflare Workers and Pages, Aikido PR Checks — every one of them `queued` with zero runs on the merge commit and identically on commits aged 30, 61 and 77 minutes, beside `actions/runs` reporting `total_count: 0` for the repository's whole history and no `.github/workflows` directory.
That is a deploy state ESTABLISHED rather than assumed: nothing is pinned to the merge to watch, so the honest report is the non-event.
Ask it of several ages rather than several apps, because the apps agree for the same reason and tell you nothing new.

The way to tell them apart is to stop reading checks and read the artifact.
Fetch the deployed file and compare its bytes to the same path at each recent commit; the commit it matches is the commit that is actually live.
That also answers the gate's real question, which is not "did a build report success" but "is production the code on `origin/main`".

Measured 2026-11-12 on `your-org/your-university_scheduler`, a Cloudflare Workers Builds repo where a push to `main` is the deploy:

- `544b382` (20:00:43Z): suite created 20:00:46Z, **0 check runs**, never updated, still `queued` 4 h 32 min later.
- `7a1eb64` (the previous day): suite created 20:12:13Z, updated 20:12:36Z, completed/success, 1 check run — a 23-second deploy.
- The live `data.js` was byte-identical to `7a1eb64`'s and 59 bytes different from `544b382`'s, so the day's refresh had reached `main` and not the students.

Two traps on the way to that measurement:

- **The deployed artifact's own version token may not move**, so "the live token equals main's token" can be true while the content is a day stale. Pick an identity that the change you care about actually moved, which usually means hashing the file whose content changed rather than reading a cache-busting query parameter.
- **`cf-cache-status: HIT` neither confirms nor excludes an edge cache**, because a static-assets handler ignores the query string, so a cache-busted URL hits anyway. The zero-check-runs table is what settles it: a build that produced no runs deployed nothing for a cache to hold.

So add a fourth item to any "establish the deploy state another way" method for a repo with no freeze script: **the live artifact must already match `origin/main` before you merge**, not only after.
A merge into a branch whose last deploy silently never ran puts a second build into an unresolved queue, and on this repo the ledger already held a zero-second production refusal whose leading candidate cause was two builds close together.
Retrying the build is the owner's step, not an unattended session's, so the right move is to hold the merge, report the incident with its queries, and leave the green pull request open.

## The repository's own DEPLOYMENTS count is the reading that separates the two cases cheaply

The live-artifact comparison above is the right gate, and it needs a URL to fetch.
Where the question is only "would merging deploy anything at all?", there is a cheaper and more decisive reading, and it is a reading the queued suites cannot give: **`gh api repos/O/R/deployments --jq 'length'` over the repository's WHOLE history.**
Every build service that deploys on push — Cloudflare Pages and Workers Builds, Vercel, Netlify, Render — records a GitHub deployment per build, so a long-lived repository with ZERO deployments has never had a push deploy anything, and its queued zero-run suites are the quiet kind rather than the stuck kind.
Its strength comes from the length of the history: zero across one afternoon says nothing, zero across a repository's whole life says the wiring was never there.

Measured 2026-11-29 on `your-org/your-extension-project`, at 119 pull requests, before merging #119 into `main`:

- Four check suites — `claude`, `fly-io`, `cloudflare-workers-and-pages`, `aikido-pr-checks` — all `queued`, `conclusion: null`, **0 check runs**, both on the pull request head and on the merge commit afterwards. That is the ambiguous shape, four times over, with two deploy apps among them.
- `gh api repos/your-org/your-extension-project/deployments --jq 'length'` → **0**. `gh api .../actions/workflows --jq '.total_count'` → **0**. No `wrangler`, Cloudflare, Netlify or Vercel file tracked. The only local Fly process was `flyctl agent run`, the daemon, not a deploy.
- After the merge, pinned by my own merge SHA: 0 check runs, 0 deployments created, no workflow runs. The merge deployed nothing, which is a NON-EVENT to report rather than something to force.

Say which reading you could NOT take.
`flyctl releases --app <name>` would have dated the production box's last release directly and it refused with "no access token available"; an unattended seat should not go looking for one, and it did not change the answer, because with no workflow and no deployment nothing in GitHub can trigger a deploy at all.
Four independent readings agreeing is what licenses a merge where the freeze gate is UNESTABLISHED for want of a `scripts/deploy-freeze.sh`, and the report must say that the gate was unestablished and name the readings that replaced it.

There is a second, cheaper resolver for the case where there is no deployed artifact to fetch at
all: **read the same suite shape at the previous two merges to the same branch.**
An app that never reports produces the identical `queued` / `latest_check_runs_count: 0` row on
every merge, so three merges showing one shape settles it in two API calls, with no live bytes
needed. An app that normally deploys leaves a completed suite with runs on the earlier merges, and
then your merge's bare `queued` row is the anomaly rather than the norm.

Pair it with the positive control that the probe could see presence: `repos/O/N/actions/workflows`
answering `total_count: 0` proves the repository has no workflow that could ever publish a check, so
the installed apps' suites are all there is.

Measured 2026-11-29 on `your-org/your-extension-project`: four installed apps (`claude`, `fly-io`,
`cloudflare-workers-and-pages`, `aikido-pr-checks`), every one `queued` with 0 runs on the merge
just made AND on both merges before it, against 0 registered workflows — so merging that repository
starts nothing, which is a non-event to report rather than a deploy to chase.
