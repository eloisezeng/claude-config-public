---
name: a-kill-report-naming-one-test-is-the-harnesss-first-failure
description: A mutation harness that prints one test beside `killed` printed its FIRST failing assertion, so that label cannot tell you whether the obligation test you just wrote fired at all
metadata:
  type: feedback
scope: global
---

A mutation harness that prints `killed  <mutant>  -> ✖ <test name>` is almost always reporting the FIRST `✖` line it found in the run's output, not the set of assertions that fired.
The project's own harness does it in one line — `next(line for line in out if line.strip().startswith("✖ "))` — and nothing in the report says so.

That matters the moment you write a test specifically to pin a property and arm a mutant for it, because the standing rule is to attribute a kill to its assertion LABELS.
The harness will happily credit a long-standing broad sweep that happens to run first, and your new obligation table reads as unmeasured — or, worse, as riding on the sweep.
A table with no discriminating power of its own then survives every round, and the next person deletes the sweep and loses the property.

**Why:** the printed label is a sample of size one from an unordered-by-relevance list, and the thing you want to know (did MY assertion fire?) is exactly what a first-match filter cannot answer.

**How to apply:** arm that one mutant on a COPY, run only the file holding your new test, and read the full failing-tests list.
`git archive HEAD | tar -x -C <scratch>` plus a single scripted substitution gives the copy; assert the tracked tree is unchanged in the same command, which is also the rule in [[never-arm-a-fault-in-an-auto-syncing-tree]].
Where the test file imports only built-ins and relative sources, no `node_modules` is needed, so the copy is seconds rather than a worktree install — [[a-worktree-needs-its-own-node-modules]].
Then record BOTH killers and the count, as "2 failing of 4", so the claim is about the assertions and not about the harness's summary line.
Measured 2026-11-29: a `your-extension-project.page/ -> customization` mutant was reported killed by a two-language sweep in both languages, and the R-526 obligation table written in the same commit turned out to kill it by name too — which the report had given no evidence for either way.

Related: [[a-mutant-killed-only-by-a-structural-assertion-is-a-live-defect]] · [[a-mutants-killer-is-decided-by-which-input-difference-the-assertion-rests-on]] · [[a-mutant-must-arm-where-the-consumer-reads]]
