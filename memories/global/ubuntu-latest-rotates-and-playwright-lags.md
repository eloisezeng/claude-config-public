---
name: ubuntu-latest-rotates-and-playwright-lags
description: GitHub rotates the `ubuntu-latest` label to the new LTS before Playwright publishes a chromium build for it, so a browser job on that label stops being able to INSTALL a browser and every pull request becomes unmergeable with no code change anywhere — pin the image, and make the unpin test the install step rather than how old the label looks
metadata:
  type: reference
scope: global
---

`runs-on: ubuntu-latest` is a moving target. When GitHub rotates it to a new Ubuntu LTS, `npx playwright install --with-deps chromium` fails outright on the new image until Playwright ships a build for it:

    Error: ERROR: Playwright does not support chromium on ubuntu26.04-x64

Measured 2026-11-12 on `your-org/your-university_scheduler` run 43128440874, with `playwright: ^1.49.0` resolving to **1.60.0 — the newest release**, so upgrading the dependency is not a fix during the gap.

Three things make this expensive out of proportion to its size:

- **Nothing in the repository changed.** The break arrives on a schedule nobody in the project controls, so it reads as "my branch broke CI" and sends you looking at your diff.
- **It fails before any test runs**, so a failure report built from assertion output says nothing at all. Read the failing STEP's name first; the step was `Install Playwright`, not a test.
- **If that job publishes a required check**, every pull request in the repository is unmergeable for the duration, including ones that have nothing to do with browsers.

Pin the job to the LTS label the suite's green runs have actually used (`ubuntu-24.04`), and write beside the pin what would make unpinning safe: **whether `npx playwright install --with-deps chromium` succeeds on the current image**, never whether the pinned label looks out of date. A pin whose justification is only "it was broken once" gets modernised away by the next session that reads it.

Pin only the jobs that need it. A job that installs no browser is unaffected, so leaving the repository's other workflows on `ubuntu-latest` is a decision to state rather than an oversight to tidy, and it keeps the pin's blast radius legible.

Billing is unchanged: both labels name the same 2-core x64 runner. The job NAME must not change, because a job that stops publishing a required check name publishes no status at all and leaves the pull request unmergeable for ever — which would turn a one-line fix into the problem it was fixing.
