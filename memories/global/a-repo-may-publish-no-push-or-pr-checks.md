---
name: a-repo-may-publish-no-push-or-pr-checks
description: "A repo can deliberately publish NO check on a push or a pull request, so a merge-on-green mandate waits for a tick that will never appear and the required gate is a LOCAL script; the deploy to watch afterwards may not exist either"
metadata:
  node_type: memory
  type: reference
  scope: global
---

A merge mandate phrased "every required CI check green on the head you are merging" assumes the repo publishes checks.
A repo can decide, in writing, that it publishes none — and then the mandate is unsatisfiable rather than unsatisfied, which is the same shape as [[a-queued-check-suite-with-no-runs-is-a-deploy-that-never-started]] seen from the other side: there, zero check runs meant a deploy path had silently stopped; here, zero check runs is the DESIGN.

Read the workflow's own `on:` block before reading its name or its steps — and first check that a workflow file EXISTS at all, because the repo may have no `.github/` directory, leaving that prescribed command with no subject.
Measured 2026-11-26 on `your-org/your-web-app-2026` merging #85: `find .github -type f` returned nothing, so there was no `on:` block to settle it with; what settled it was the header of `scripts/merge.sh`, which states in prose that "nothing on GitHub checks this repository's pull requests" and that the `local-check` commit status its sibling `scripts/push.sh` posts "is the only evidence a merge has, so this script refuses to merge without it".
A repo that documents the absence in the gate script is the common case, because that is the file that has to explain itself; grep the merge/push scripts for the words before searching for a workflow that is not there.
`on: workflow_dispatch` alone means the file runs only when somebody presses the button, so GitHub bills zero minutes and reports zero checks, and nothing about a push or a pull request will ever turn green.
Measured 2026-11-18 on `your-org/your-project`: `.github/workflows/ci.yml` is `workflow_dispatch` only, by the recorded decision in `docs/adr/0002-checks-run-on-the-mac.md` — the checks run on the development Mac instead, because the Mac is arm64 macOS and production is amd64 Linux, so the workflow is kept as an on-demand Linux second opinion rather than as the gate.

A FAIL-CLOSED settle detector cannot tell this design from its own bug, and says so in the detector's vocabulary rather than the repo's.
Measured 2026-11-26 merging `your-org/your-project` #175: `~/.claude/bin/ci-green.sh <sha> main` printed `workflows=[] expected_jobs=[] VERDICT: NOT-GREEN -- derived an EMPTY required-job set (parser failure, not a pass)` beside one green third-party app check.
That refusal is correct as a default and wrong as a verdict here, and the two readings are byte-identical, so never resolve it by widening the detector or by trusting the empty set: read the `on:` block, which settles it in one command.
Say in the report WHICH reading you took and what you read to take it.

Where that is the design, the required check is a LOCAL program, and finding it is the whole job:

- a `pre-push` hook runs the FAST set before every push, and it may be installed through `core.hooksPath` rather than at `.git/hooks/pre-push` — so an absent file at the conventional path proves nothing, and `git config --get core.hooksPath` is the first thing to read (I read the conventional path, found nothing, and briefly believed an inherited brief was wrong about the hook existing);
- a merge script runs the FULL set on the exact head it is about to merge, usually in a scratch checkout, and merges only if it passed. That script IS the gate: running it is how the gate is satisfied, and there is no tick to wait for either before or after.

Ask the freeze or deploy script what a merge actually does, rather than assuming a merge restarts production.
The same repo's `scripts/deploy-freeze.sh status` printed `CLEAR` followed by the reason there is nothing to watch: production changes only when someone re-runs `deploy/provision.sh` on the server, and no workflow runs on a push or a pull request.
So "after merging, watch the deploy pinned by your merge SHA" has no subject here.
Report that non-event plainly, and never force a deploy, re-run a workflow or push an empty commit to manufacture one — [[watch-the-run-you-triggered]] and [[a-gated-deploy-step-makes-the-image-check-unsatisfiable]] are the same refusal for the cases where a pipeline exists but shipped nothing.

**Why:** a gate you cannot satisfy and a gate that does not exist are indistinguishable from the outside, and both read as "not green yet" — so the honest-looking action is to wait, which here means waiting for ever while a finished branch sits unmerged.

**How to apply:** before merging anywhere, look for a workflow file at all, then read its `on:` block, `git config --get core.hooksPath`, and the repo's own freeze/merge scripts, and state in one line which program is the required check and whether any deploy follows.
Where the freeze script itself is ABSENT, that gate is UNESTABLISHED rather than clear: establish the deploy state from a read-only fleet query instead and say which reading you took (`scripts/fleet-status.sh` exit 0 / "settled", one machine, no drain in flight, the live image an ancestor of `origin/main`). A repo with no push or pull-request trigger has a local gate; run it and merge on its verdict.
