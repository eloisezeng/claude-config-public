---
name: a-batterys-suite-list-decides-which-mutants-it-can-verify
description: A mutation battery's registered SUITES, not its edit format, decide which mutants it can verify; one it cannot read reports SURVIVED
metadata:
  type: feedback
scope: global
---

Before deciding that a mutation harness "cannot express" a mutant, read its SUITE LIST, because that is the binding constraint and the expressibility question is usually the lesser half.
A battery that runs no browser suite reports a mutant whose only killer is a browser case as SURVIVED, which is a claim about the script rather than a verdict about the code — and a tool taught to arm the harder EDIT without also gaining that suite is strictly worse, because the mutant then looks registered and verified while being read by nothing.
So owe both halves in one change, with a positive control proving the new suite row can fail, or arm by hand and record the finding where the next reader of the prediction will stand.

**Arming a two-site mutant by hand is cheap and the derivation is the only expensive part.**
Three runs of one six-case spec plus three builds cost under two minutes; deriving the shape cost an hour.
Find the ONE function both halves share rather than the two the plan names — a read usually reaches storage through a helper the write's sibling also names, so the interception point is that helper and not the public method.
Then check what the mutant's bypass FREEZES: skipping a durable write freezes the revision another read path compares against, so an advancing in-memory copy answers `stale` and the red lands at the wrong case.
Keep the live readers passing: that is what makes the kill attributable to the one case the plan names.

**Prove it where the consumer reads**, which for a browser case is the BUILT bundle: grep the mutant in `dist/` before the armed run and confirm it is absent after the restore, then show the tracked file equal by sha256 to its own object at HEAD with `git status` clean.
See [[a-mutant-must-arm-where-the-consumer-reads]], [[a-mutation-battery-is-bounded-by-the-module-it-ran-in]] and [[never-arm-a-fault-in-an-auto-syncing-tree]].

**TypeScript forbids a line terminator before `as`.** A cast wrapped across two lines fails the build at the mutant's own line (`Expected ")" but found "as"`), which reads as a bad mutant rather than as bad wrapping, so keep every `as` on one line when arming.

A copy under a job's tmp directory dies with the job, so a mutation copy handed to a successor goes somewhere durable — `git worktree move` keeps its registration and its `node_modules` symlinks — per [[an-arc-directory-in-a-job-tmp-dies-with-the-job]].
