---
name: a-generator-writing-a-fixed-tracked-path-clobbers-the-last-run
description: "A per-run artifact generator that writes to ONE fixed TRACKED path silently overwrites the previous run's committed artifact — `loop.py converge` does this to `convergence.json`; check `git status` on the path it writes, and file per-run artifacts under per-run names"
metadata:
  node_type: memory
  type: reference
  scope: global
---

A tool that produces a **per-run** artifact but writes it to **one fixed path that is tracked in git** does not produce a new file: it replaces the last run's committed record, and nothing in its output says so.

`loop.py converge --arc <arc> --range BASE..HEAD` is the measured instance. It prints `wrote <repo>/convergence.json — commit it, and name it on the pull request's `Convergence:` line`, which reads like a creation. In `your-other-project` that path is **already tracked and already holds a different arc's artifact**, so the run left `M convergence.json` in the working tree: this arc's record standing where an earlier arc's record used to be. Committing it as printed would have deleted that arc's provenance in the same commit that claimed to add this one's.

**Why no guard catches it.** The CI check (`scripts/ci-convergence-line.mjs`) accepts any path matching `^[\w./-]+\.json$` and verifies it against THIS pull request's commit range, so a correct-looking artifact at the clobbered path passes every check. The loss is in a file nobody is looking at.

**How to apply.** After running any per-run artifact generator, `git status --short -- <the path it named>` before committing: `M` means you overwrote something, `??` means it is genuinely new. Where it is `M`, copy the output to a per-run name, restore the tracked file with `git checkout --`, and name the copy instead — the tree usually already shows the convention (`docs/notes/convergence-com-appraisal-part-a.json` beside the root file was the precedent here). Commit such an artifact **alone**, touching nothing else, because a gate that excludes artifact-only commits from the range it demands be covered cannot exclude a commit that also carried code — the artifact cannot describe the commit that adds itself.

Related: [[a-body-parsed-ci-gate-is-re-read-only-by-a-new-push]] (the artifact commit is the push that re-reads the body, so the two are satisfied together), [[a-closed-round-cannot-accept-a-retrospective-row]], [[a-precondition-guard-cannot-gate-the-last-step]].
