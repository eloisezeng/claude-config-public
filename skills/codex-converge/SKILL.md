---
name: codex-converge
description: Use when building a feature or fixing/auditing a codebase with the full cross-AI convergence loop where Claude and Codex check each other at every stage. Runs brainstorm → spec → converge → plan → converge → execute → review-till-converge, pairing each Claude artifact with an independent Codex critique and looping until both AIs agree there are no remaining unresolved findings. Invoke when the user says "use the convergence workflow", "have claude and codex work together", "codex-converge", or asks for a thorough Claude↔Codex build/fix/review with Playwright verification.
---

# Codex-converge — the Claude↔Codex convergence build/fix loop

The job: produce high-quality changes by never letting one AI's work go unchecked.
At every stage, Claude writes the artifact and Codex independently critiques it (or vice-versa), and you loop until the two AIs converge.
This is the default pipeline for anything non-trivial: building a feature, fixing bugs, or auditing a codebase.

Use the superpowers skills for the Claude-side discipline (`superpowers:brainstorming`, `superpowers:writing-plans`, `superpowers:test-driven-development`, `superpowers:subagent-driven-development` / `superpowers:executing-plans`, `superpowers:requesting-code-review`, `superpowers:verification-before-completion`) and the Codex CLI for the independent second opinion.

## When to use

- Building a feature, fixing a bug, or auditing/cleaning a codebase where correctness and quality matter.
- Any time the user wants Claude and Codex to "work together" or check each other.
- Not for trivial one-line edits — use judgment; the loop has overhead.

## Setup

- Work in an isolated git worktree off the canonical base branch (`superpowers:using-git-worktrees`), so the change is cleanly reviewable.
- **Establish the base branch from the task, not from habit.** It is whatever this work will merge into — the PR target, or the repo's default branch (`git symbolic-ref refs/remotes/origin/HEAD`). Do not assume `origin/main`; a repo whose target is `develop` or a stacked branch will otherwise be reviewed against the wrong range for the entire loop.
- **Pin it once and write it to the progress file:** `BASE=$(git rev-parse <that-branch>)`. Every later review is scoped to this SHA. Re-resolving "the base" at review time is how a review silently covers the wrong range.
- Establish a green baseline first: run the test suite and the type-checker; record the numbers.
- Track phases as a task list so the loop survives a usage-limit reset; keep a short progress file on disk with the locked decisions.

## Preflight (once per machine, and re-check if a 5.6 call 400s)

GPT-5.6 requires Codex CLI **≥ 0.144.0** (OpenAI's documented minimum).
Locally verified 2026-08-03: 0.141.0 fails, 0.146.0 works.
An older CLI does not fall back — it returns `400 invalid_request_error: The 'gpt-5.6-sol' model requires a newer version of Codex`.
Check with `codex --version`; upgrade with `codex update`.

Note that `codex --version` reports the binary on PATH, which can lag the Codex desktop app.
The desktop app refreshes the shared `~/.codex/models_cache.json`, so a model can *appear* in the catalog while the CLI on PATH still rejects it.
Trust a live probe, not the catalog listing.

## Always set the Codex effort — binds every call

**ALWAYS set the effort explicitly. Sol defaults to `low`.**
Selecting Sol without an effort runs the flagship at its weakest reasoning and can be *worse* than Terra at `high`, while costing more; Terra and Luna default to `medium`, which quietly runs an escalated stage at everyday depth.
Naming the tier without the effort is the single most expensive mistake in this skill — closely followed by naming a profile that does not exist on *this* machine, which fails *silently* rather than merely weakly.

An effort the chosen model does not support is a hard `400`, not a downgrade.
The error's "supported values" list is **model-scoped**, so a rejection seen on Luna does not mean the level does not exist — `ultra` 400s on Luna and succeeds on Terra.
Check the model's own ladder in the catalog before concluding a level is unavailable.

The full tier table, profile list and per-stage routing are in `references/model-routing.md`.

## The pipeline (loop each ↔ until convergence)

Run the stages in this order.
Before each stage, read the reference file(s) its line names, in full, unless they are already in this session's context.
The reference files hold that stage's rules VERBATIM — they were moved out of this file to keep its per-invocation cost down, not because they are optional.
Every reference file lives in `~/dotfiles/claude/skills/codex-converge/references/`.

0. **Cost preflight** — before the first paid launch; round 1 is GATED on it.
   Before stage 0, read `references/model-routing.md`, `references/codex-cli.md`, `references/stage-0-cost-preflight.md` and `references/loop-ledger-and-profiling.md` — the first Codex call of the arc happens here, and every launch from here on is attributed, ledgered, round-gated and closed per finding.
1. **Brainstorm (Claude + Codex).** Before stage 1, read `references/stages-1-2-brainstorm-and-spec.md`.
2. **Claude writes the spec — and answers the REACHABILITY GATE inside it** (five written questions, each with a measured number and its query). Same file as stage 1.
3. **Codex ↔ Claude converge on the spec.** Before stage 3, read `references/stages-3-5-spec-and-plan-convergence.md`, `references/review-rounds.md` and `references/loop-round-strategy.md` — the lens, scorecard and round rules apply to EVERY panel, document panels included.
4. **Claude writes the implementation plan — but answers the NECESSITY GATE first.** Before stage 4, read `references/encode-guards.md` (the plan gets a guard task for every mechanically checkable constraint); the gate itself is in the stages 3–5 file.
5. **Codex ↔ Claude converge on the plan** (plus the cheap traceability pass and the separate contradiction question). Same files as stage 3.
6. **Execute the plan — Claude or Codex, by task type.** Before stage 6, read `references/stage-6-execute.md` (TDD evidence, `loop.py run` for per-task gates, and every precondition and mechanical gate for a Codex `--write` run).
7. **Codex ↔ Claude review each other's work — till convergence.** Before stage 7, re-read `references/review-rounds.md` and `references/loop-round-strategy.md` if they are not in context, and the "Reviewing Codex-authored code" part of `references/stage-6-execute.md` when any range on the branch is Codex-authored.

Then finish (below).

### Section index — where each part of this skill lives

In the skill's original order, so "above" and "below" in any reference file mean this order:

| Section | File |
| --- | --- |
| When to use · Setup · Preflight (per machine) | this file |
| Model routing (Selecting a tier — real syntax · Stage routing) | `references/model-routing.md`; the effort rule is in this file |
| The Codex CLI (Scoping the review · Enforcing the output contract · the `codex:*` plugin) | `references/codex-cli.md` |
| The pipeline, step 0 | `references/stage-0-cost-preflight.md` |
| The pipeline, steps 1–2 | `references/stages-1-2-brainstorm-and-spec.md` |
| The pipeline, steps 3–5 | `references/stages-3-5-spec-and-plan-convergence.md` |
| The pipeline, step 6 · Who implements | `references/stage-6-execute.md`; the independence rule is in this file |
| The pipeline, step 7 · Review rounds (Who writes the fix · Micro-review · Freeze discovery) | `references/review-rounds.md` |
| Encode constraints as guards (…then in the SHAPE) | `references/encode-guards.md` |
| Convergence definition — one gate | this file |
| Keeping the loop short — preflight gate, cadence gate, finding outcomes, profiling, scoped runs, mutation runs | `references/loop-ledger-and-profiling.md` |
| Keeping the loop short — remedy shape, `--write` per tree, do not fix mid-panel, slices, treadmill, generators, census, overlap, reuse, deltas, panels, deferral, wasted mechanics | `references/loop-round-strategy.md` |
| Keeping the loop short — a compaction mid-loop | this file |
| Finishing | this file |

When `run-codex.sh` refuses a stale `--policy-version` and says to re-read SKILL.md in full, re-read this file AND every file under `references/`.

## The one rule that cannot bend — independence

Codex is allowed to implement plan tasks. **The one rule that cannot bend: whoever wrote the code does not review it.** Codex-implements means Claude reviews; it never means Codex reviews its own diff, because author/reviewer independence is the only thing this whole loop buys.
The conditions under which Codex may write, and the ledger that proves who reviewed each range, are in `references/stage-6-execute.md`.

## Convergence definition — one gate

A stage is converged when **every** finding raised by either side has a recorded disposition.
No finding at any severity expires silently, and "zero high findings" is *not* the gate — a round with an unaddressed medium is not converged.

The permitted dispositions differ by severity, and there is exactly one way to release a blocker:

| Severity | May be resolved by |
| --- | --- |
| `critical`, `high` | **fixed** in the artifact, or **adjudicated as not a defect** with written evidence. Deferral is not available to the agent. The single exception is the user's own explicit, recorded risk acceptance — she can release a blocker; you cannot, and you must ask rather than assume. |
| `medium`, `low` | fixed, adjudicated as not a defect with written evidence, or deferred with a written reason. |

Read the gate off the validated JSON, never off the prose summary.
A summary that says "looks good" above a `high` finding is a real and observed failure mode.

A confirming round after the first clean result is SCOPED to what the last fix actually invalidated, and it is owed only when that fix touched production behaviour — a test-only, golden or documentation fix does not re-earn the full panel.
That scoped round is the LAST one for the region unless it raises a NEW production-risk finding; one more low-value observation is not a reason to buy another.
An unconditional extra round is ceremony, and ceremony is exactly what the round-1 preflight prices: record the stop as a bound (`--stop`), never as "until no findings".
Keep "safe to ship" and "all review work complete" as separate verdicts — the first does not wait on the second, so an otherwise-shippable artifact is never held behind unrelated hardening.

**Reproduce a reviewer's claim before acting on it** — run the scenario yourself; the minute it costs pays either way.
Either the claim is right and you now know the exact shape (verified here: SQL `json_extract` takes the FIRST duplicate key, JS `JSON.parse` the LAST), or it is right about the risk while its recommended fix is wrong — one proposed validator-flag tightening could not be reproduced and would have re-introduced a narrowing bug from two rounds earlier; it was rejected with evidence, the class fixed instead, and the rejection recorded in the spec.
Never tighten a guard to match a validator whose acceptance set you have not measured.

Adjudicate a disputed finding in the contract, never by softening the prompt so the finding stops appearing.
Use evidence appropriate to the claim and the stage: a primary source or an explicit spec line is sufficient during spec and plan convergence, when no implementation exists yet.
Once the behaviour is implemented, a claim about executable behaviour additionally needs a pinning test.
Carry adjudicated disputes into the next round's `<verified_environment_facts>` block (`Do not re-report X — adjudicated against <primary source>`) so a settled question does not consume every subsequent round.

## A compaction mid-loop

**A compaction mid-loop is not a reason to re-read the arc.**
This skill already keeps the loop's position on disk — the round scorecard, the `loop.py` ledger, the pinned range, and the verdict files — so after an auto-compaction the summary plus those artifacts ARE where the loop stands; resume at the next round step instead of re-reading the spec, the plan, or the diff to get back up to speed.
If you genuinely need the next action, read ONE of them (one verdict file, one `git show` of the pinned range, one `loop.py` status line) and nothing more.
Measured 2026-09-14 over 5,660 automatic boundaries: every compaction re-injects a median 85,542 tokens before the loop does anything — about half the post-compaction window, this SKILL.md being 20 KB of that — and buys back a median 54K tokens, 32 assistant turns and 8 tool calls for a median 144-second stall. Orientation reads spend that in a handful of calls, and one session compacted 232 times.
`hooks/compaction-recovery.mjs` fires on SessionStart `source == compact` and escalates against a trailing 60-minute window: at the SECOND compaction recovery reads are FORBIDDEN and you checkpoint the round into the ledger and hand off, and the THIRD is an unconditional handoff — `[[trust-the-compact-summary-do-not-rebuild-the-window]]`.

## Finishing

- Verify the real artifact, not just the code — for UI, check the running page as an end user would (`~/.claude` global verification prefs).
- Respect the chosen ship target (e.g. stop at a PR vs merge+deploy); don't exceed it.
- On a usage-limit / API error, route around it and resume after reset — never abandon the loop. No paid overage unless told.
