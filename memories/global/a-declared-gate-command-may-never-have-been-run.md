---
name: a-declared-gate-command-may-never-have-been-run
description: A gate declared as a COMMAND in a handoff, runbook or lane ledger is an unexecuted claim — run it the moment you inherit it, because it fires only at the end, where it blocks the close and nobody can tell a broken check from unfinished work
metadata:
  type: feedback
  scope: global
---

A `done-check:` line, a runbook's "verify with", a lane's closing condition: each is written at the START of a job and executed at its END, by someone else. Nothing in between runs it. So it is a CLAIM about a command, in exactly the shape of settled ground truth, and the author never saw it pass or fail.

**Why the failure lands at the worst moment.** The check's whole job is to gate the close, so a broken one surfaces only when the work is finished — where a refusal is indistinguishable from "the objective is not done". The honest response then costs a window: re-measure the objective, discover the work WAS complete, and only then suspect the check.

Measured 2026-11-12: an inherited `done-check:` called `gh-axi pr list --state open --head <branch> --json number,headRefOid --jq '.[0]'`. That tool accepts neither flag. It answers `error: "unknown flags for gh-axi pr list: --json, --jq"` with `code: VALIDATION_ERROR` — **and exits 0** — so the check's `p=$(…); test -n "$p"` read the error text as a successful answer and then grepped a SHA out of it. No invocation of that CLI could satisfy the check at all: its `pr view <n>` prints no head SHA either, so no reading of it can compare a pull request's head to a branch's head.

**Run the gate on the day you inherit it, not on the day it must pass.**

How to apply:

- **Extract the command from the document and execute it, first turn.** A non-zero exit this early is information (the work is not done yet); a VALIDATION or usage error is a defect in the check. Those two look identical in an exit code, so read the output.
- **Repair the check in the same change, never argue past it and never reach for the escape hatch first.** A `--no-done-check`-style override on a check that is merely BROKEN converts a repairable gate into no gate — `[[answer-five-written-questions-before-implementing]]`.
- **A tool that prints an error and exits 0 poisons every `test -n "$output"` built on it.** Make the probe require the SHAPE of a success (`grep -qE '^count: [1-9]'`), which an error message cannot accidentally satisfy, rather than requiring non-emptiness, which it always does — `[[a-control-must-match-the-probes-shape]]`.
- **Prefer a measurement the gated party cannot author over a field the tool happens to expose.** Replacing "ask the API for the pull request's head SHA" with "the local HEAD equals `git ls-remote origin refs/heads/<branch>`" is both side-effect-free and immune to the API's own lag — `[[a-pr-head-can-lag-a-landed-push]]`.
- **STRIP THE DOCUMENT'S QUOTING BEFORE YOU RUN THE COMMAND, or your own run is fail-open.** A `done-check:` line in Markdown is usually wrapped in backticks, and `bash <file>` whose content is `` `bash -c '…'` `` treats the backticks as COMMAND SUBSTITUTION: bash runs the inner command, captures its output, and executes that output as a command. An inner command that exits non-zero while printing nothing therefore leaves an EMPTY command, and the outer bash exits 0. The quoting silently converts the gate into a tautology, so the failing and passing cases are indistinguishable (measured 2026-11-12: the same check read exit 0 both as-written and stripped, and only a control — the identical stripped command pointed at a branch with no remote ref and no pull request, exiting 1 — separated them).
- **A gate that currently exits non-zero is only half-proved.** State plainly that its POSITIVE side is unproven until the condition exists, and confirm it passes once before relying on it; the repaired check above was confirmed from both sides once the pull request existed — `[[a-guard-must-be-satisfiable-not-just-failable]]`, `[[absence-needs-a-probe-that-could-see-presence]]`.

Related: `[[verify-claims-against-artifacts]]`, `[[an-inherited-environment-fact-is-a-stale-measurement]]`, `[[control-a-settle-detector-on-captured-output]]`, `[[ops-lane-ledger]]`.

**A close-time gate can be falsified BY the completion it gates, which is the worst case of this
class** — it reads as unfinished work at the one moment the work is finished, and the override is
right there. Measured on your-project (2026-11-19): a lane's done-check asserted
`git diff --name-only origin/main...<head>` was non-empty, to prove the branch carried four required
surfaces. That is true for the whole life of the branch and false the instant it merges, because
`origin/main` then contains the head and a three-dot diff from the merge base is empty. So the check
failed with "the branch changes no files" on a merge that had just passed ten of ten gate steps. The
repair is the one the rule above already demands — fix the check, in the same change as the close —
and the fix was to take the diff against the base the work was MERGED ONTO (the merge commit's first
parent) and to ASSERT the merge rather than assume it, which left the gate strictly stronger. Before
inheriting any close-time gate, ask what its predicate reads in the state where the objective has
ALREADY succeeded; a gate nobody has evaluated in that state is a gate nobody has evaluated.

**Its REPORTING half is unproven too, and it fails open.** A gate that silences its probe's stderr
(`… 2>/dev/null`) collapses two different facts into one: the probe THREW, and the remote did not
answer. The gate then says "printed nothing — UNESTABLISHED", which accuses the SUBJECT, and the
thrown case is the likely one, because the gate's own call is the part nobody has executed.
Capture stderr and print it on the empty-output path. Measured 2026-11-22: a done-check's gate read
"the deployed email probe printed nothing" against a correctly deployed machine; by hand with
stderr it was `RangeError: Invalid time value`, because the probe parses its third POSITIONAL as a
date (`Date.parse(process.argv[3])`) and the gate passed the literal word `now`, which is `NaN` —
and the slot could not be omitted, since the next argument is positional too.

**A "clean tree" clause scoped to a DIRECTORY is unsatisfiable the moment anything else writes control files there, and the other writer is usually the dispatcher that launches the seat the gate judges.** The clause reads as a careful scope — `test -z "$(git status --porcelain design docs)"` names only the two directories the deliverable lives in, rather than the whole tree — and that is exactly what breaks it, because the handoff dispatcher drops its record, its lock and one watch file beside the handoff document, which lives in one of those directories. The write happens AT LAUNCH, so the gate is dirtied by the very act of starting the seat that must satisfy it, and it is dirtied again on every retry, nudge and re-dispatch. Measured 2026-11-27 on the your-project mockup lane: three such control files had also been committed by accident in an earlier `git add docs`, so the clause read two tracked-and-modified files plus one untracked one, and the done-check exited 1 on a job whose deliverable was finished, published and pushed. Ask of any clean-tree clause WHO ELSE WRITES into the paths it names, and expect the answer to be your own tooling. Repair it by untracking the control files and ignoring the pattern (`*.md.dispatch*`), which leaves them on disk where the dispatcher and the lane ledger read them, rather than by widening the clause to exclude them by name — a named exclusion goes stale on the next file the dispatcher invents, and the timestamped watch file has a different name every launch — `[[a-deliberately-exempt-member-breaks-every-population-guard]]`. Prove BOTH sides, since a clause that merely stopped failing proves nothing: this one exited 1 before the repair and 0 after, on the same commit's content.
