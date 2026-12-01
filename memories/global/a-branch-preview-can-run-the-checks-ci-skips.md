---
name: a-branch-preview-can-run-the-checks-ci-skips
description: Where a deploy platform builds branch previews, the preview is a real environment for the LIVE checks that pull-request CI skips, and its URL lives in the check run's output rather than in any config file
scope: global
metadata:
  type: feedback
---

A pull request's CI cannot run a check that needs a deployment, so any suite with a
live half silently runs only its repository half on a branch — and that is the half
least likely to catch a deploy-shaped defect. Where the deploy platform builds a
preview per branch commit (Cloudflare Workers Builds, Vercel, Netlify), that preview
IS a real deployment of the exact commit, and running the live half against it makes
the pre-merge evidence STRONGER than CI, not weaker.

Find the preview address in the **check run's own output**, never in a config file or
a predictable hostname: Cloudflare's Workers Builds check run carries both a
`Preview URL` and a `Preview Alias URL` in its summary, and only the alias is stable
per branch. Read it with the check-runs API and point the live check's origin
variable at it.

This also answers the case where a branch receives NO CI run at all. A merge gate
reading "every required check green" is satisfied vacuously when a repository has no
required checks, which is the default on a free private repository with no branch
protection. The honest substitute is not to merge blind: run every check CI would
have run, at the exact head, and run the live half against the preview. Say in the
record which checks ran where.

Measured 2026-11-30 on `your-university_food`: the branch got zero GitHub Actions runs in
3 h 39 m while Cloudflare built the same commit successfully. Both live checks passed
against the preview with 0 failures, and the same checks passed against production
after the merge with 0 failures — the preview predicted the production result exactly.

Related: [[a-queued-check-suite-with-no-runs-is-a-deploy-that-never-started]] ·
[[watch-the-run-you-triggered]] · [[merge-green-prs-without-asking]] ·
[[an-absent-required-check-is-not-a-red-one]]
