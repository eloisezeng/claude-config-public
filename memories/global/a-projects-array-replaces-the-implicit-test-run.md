---
name: a-projects-array-replaces-the-implicit-test-run
description: Adding the first `projects` entry to a Playwright config REPLACES the implicit run rather than adding to it, so a one-project addition silently drops every other spec file with both commands exiting 0 — and `--list --project=X` counts the dependency's tests too, so the total cannot attribute; gate on per-project attribution and on the projects PARTITIONING the files, never on a frozen count
metadata:
  node_type: memory
  type: feedback
  scope: global
---

A Playwright config with no `projects` array has **one implicit unnamed project** selecting every spec under `testDir`.
The first entry you add does not join that run: it **replaces** it.
From then on a spec file selected by no project's `testMatch` is run by nothing, and a bare `playwright test` runs exactly what the projects name.

Measured 2026-11-29: adding `projects: [{ name: "mockup", testMatch: /mockup\/.*\.spec\.ts/ }]` to a config whose implicit run listed **112 tests in 16 files** made `--list` print **"Total: 3 tests in 1 file"** and exit **0**.
Sixteen files stopped being run and no command said so, because a suite that runs one file and passes is indistinguishable, by colour, from a suite that runs sixteen and passes.
This is `[[replacing-a-list-with-a-glob-changes-the-set]]` with the whole suite as the set: the count is the only signal.

So the addition is always at least **two** projects — one selecting the pre-existing set explicitly, one selecting the new directory, the first EXCLUDING the second or every new spec runs twice.

**Where ordering is required, use `dependencies`, not a comment.** Inside one project Playwright spreads files across workers in no guaranteed order, so "this spec runs first" is a wish. A separate project named as a `dependencies` entry runs first and the dependent one is refused when it fails, in the same run. That costs a third project, and a dependent project selecting **zero** files is fine — it runs nothing and exits 0.

**Two reading traps in the gate itself:**

- `--list --project=X` includes **X's dependencies' tests**, so a project selecting zero files prints the same total as its dependency. The total cannot attribute. Read `test.projectName` out of `--list --reporter=json`.
- `--project=<name-that-does-not-exist>` exits **1** naming the available projects, which is useful as a negative control; a project that EXISTS but selects nothing exits 0.

**Gate on the partition, not on a number.** Writing the old count into a guard makes every honest new test a failure, and a guard that fails on honest growth gets switched off. Derive the population from the filesystem (where the runner reads it), read the selection from the runner's own listing rather than re-deriving its glob rules, and assert both directions: **no file selected by nothing, no file selected twice**, each file only by its own family's projects. Print the counts for a human and rest no assertion on them. Fail CLOSED on an empty population and on an unreadable listing.

**A mutant in the config arms where nothing reads it.** A mutation battery whose suites are all unit-level cannot see a Playwright config mutant at all, so it reports SURVIVED — a claim about the battery (`[[a-mutant-must-arm-where-the-consumer-reads]]`). Judge a mutant config with the GUARD itself by giving the guard a `--config=<path>` pass-through, rather than writing a second copy of its reading (`[[a-guard-that-predicts-a-writer-must-be-that-writer-run-dry]]`).

