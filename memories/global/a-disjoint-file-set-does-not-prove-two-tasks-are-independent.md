---
name: a-disjoint-file-set-does-not-prove-two-tasks-are-independent
description: Before carving an unblocked half out of an objective gated on a sibling branch, follow the TESTS from your files to the contended one; a test pinning your code to a shared contract document makes a file-disjoint task gated anyway
metadata:
  type: feedback
  scope: global
---

When a brief says "wait for sibling batch X before editing", the honest next move is to measure the
overlap rather than idle on the whole objective: `git diff --name-only $(git merge-base origin/main
origin/<sibling>) origin/<sibling>` against the files your own change touches. That measurement is
necessary and it is **not sufficient**.

A task whose files are disjoint from the sibling's can still be gated, because a TEST can pin your
file to a file the sibling is editing. The gate is not the file, it is the contract.

Measured on your-extension-project, 2026-11-29. The objective retired the extension's request-and-plan flow. The
sibling batch touched 28 files including `docs/specification.md`, `service-worker.ts`,
`flow/panel.ts` and eight `panel/` files. `plugin/` appeared in **zero** of them, so the new Plugin
command looked like free parallel work. It was not: `plugin/test/commands.test.ts` and
`plugin/test/handlers.test.ts` assert that the Plugin's command table and its `HANDLERS` map agree
with the specification's own section 50.3. Any change to what a Plugin command does therefore
*requires* the matching edit in `docs/specification.md` — the one contended file. Every half of that
objective was gated, and the file-overlap measurement alone would have said otherwise.

So the check has two steps, not one:

1. Which of my files does the sibling touch?
2. For each file it does **not** touch, which tests read it — and do any of those tests take their
   expected value from a file the sibling **does** touch?

Step 2 is cheap: grep the test directory for the disjoint file's symbols and read what each
assertion compares against. A shared contract document (a specification section, a golden file, a
generated schema, a vocabulary list) is the usual culprit, because a well-built repo deliberately
pins code to it — which is exactly why the pin exists and exactly why it propagates the gate.

The payoff when step 2 comes back empty is real parallel work. The cost of skipping it is a branch
that compiles, passes its own suite, and then conflicts or reddens at the merge on a line your diff
never touched. Record the answer in the handoff either way, because the next session will look at
the same disjoint file list and reach the same wrong conclusion.
