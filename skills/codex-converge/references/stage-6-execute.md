# Stage 6 — execute the plan, and who implements (from "The pipeline" and "Who implements")

> Part of the `codex-converge` skill: `~/dotfiles/claude/skills/codex-converge/SKILL.md` says which stage reads this file.
> Every script path below (`$SKILL/run-codex.sh`, `loop.py`, `mutate.py`, `profile-loop.sh`, `review-output.schema.json`) is relative to the skill directory `~/dotfiles/claude/skills/codex-converge`, not to this `references/` folder.
> A section named in the text ("Keeping the loop short", "Who implements", "Encode constraints as guards", "the gate above/below", "the preflight above") is located by the section index in SKILL.md; "above" and "below" mean the order of that index.

6. **Execute the plan — Claude or Codex, by task type (see "Who implements" below).**
   Run the plan with `superpowers:test-driven-development` (red→green→refactor) and `superpowers:subagent-driven-development` / `superpowers:executing-plans`.
   Record the red-phase command and output for each test as you go; that transcript is the only admissible evidence that TDD actually happened.
   Keep tests and the type-checker green; commit atomically.
   **Route the per-task gate runs through `loop.py run --kind vitest|tsc` (attributed `--arc/--track/--round`), never a bare `npm test`.**
   An execute phase IS a loop — N plan tasks, one suite run each — and a bare run is invisible to the ledger, so nothing prices the repeat and `profile-loop.sh` books the whole arc as unexplained gap.
   Measured 2026-09-07: a 25-commit arc ran to completion against a 1,067-file suite with no ledger line written at all, so the one question worth asking at task 1 was never asked at any of the twenty-five.
   Scope each task's run (`--affected BASE..HEAD`, or name the files) and it stays free forever; the third WHOLE-PROJECT run trips the cadence gate ("Keeping the loop short"), which is the first boundary at which the saving is still collectable forward.
   Finish the other relevant superpowers skills (e.g. `superpowers:verification-before-completion`).

(The opening rule of this section — whoever wrote the code does not review it — stays in SKILL.md.)

## Who implements — Codex may write, under conditions


**Route to Codex** the mechanical, well-specified, high-volume tasks: applying one pattern across many sites, migrations, sweeps, renames, independent workstreams. Sol at `medium` or `high`; reach for `ultra` only when the workstreams are genuinely independent.

**Keep with Claude** anything touching the seams the project's own instructions call out — payload readers, config defaults and their boot-time backfill, schema rebuilds, money and lifecycle paths. Those bugs come from project-specific knowledge, not general coding skill, and they are exactly where a confident wrong edit is most expensive.

**Preconditions — check these before the first write-capable run:**

- **Codex can see the project's rules.** Codex reads `AGENTS.md`, not `CLAUDE.md`. The user's global config sets `project_doc_fallback_filenames = ["CLAUDE.md"]` so it falls back correctly; verify per repo by asking Codex to quote a rule that exists only in `CLAUDE.md` before trusting it to write. A repo where this fails is a repo where Codex must not implement.
- **Isolated worktree, always.** `-s workspace-write -C <worktree>`, never the main checkout. `workspace-write` still lets Codex run commands; the worktree is what bounds the blast radius.
- **One plan task per run.** Do not hand it the whole plan; a single run that half-lands three tasks is far worse than three runs.

**Run it with the launcher's `--write` mode**, which is the only supported way to get a mutating run:

```
"$SKILL/run-codex.sh" --policy-version 2026-09-11-reachability-gate-v1 --write --arc "$ARC" --track "$TRACK" --round "$ROUND" /tmp/task.txt /tmp/task-out.json /tmp/task.log "$WORKTREE" \
  -p terra
```

`--write` supplies `-s workspace-write` (never pass your own `-s`), and it refuses to start unless the workdir is a linked worktree, off the default branch, and clean.
It runs **exactly once** — no retries, because a killed attempt may already have written or committed, and a retry would inherit that partial state and silently duplicate work.
On either outcome it pins and prints `START_SHA` plus the resulting commits and changed files.

**Contract for a write-capable run** — add these XML blocks on top of the usual ones:

- `<action_safety>`: stay inside the named files; no unrelated refactors; no dependency changes; do not stage with `git add -A`; commit only the files this task touches.
- `<verification_loop>`: write the test first, run it, and **paste the failing output verbatim**, then implement until it passes and paste the passing output. That transcript is the deliverable, not a claim about it.
- `<completeness_contract>`: the task is done only when the project's own gate commands (e.g. the test suite and the type-checker named in its instructions) are green.

**Then gate the result mechanically, before reading a word of it:**

- **Require the run to finish clean**, then gate the *entire* worktree state against `START_SHA` — committed, staged, unstaged and untracked. `START_SHA..HEAD` plus untracked files silently misses modifications to already-tracked files that were never committed, which is exactly where an out-of-scope edit hides. A write run that leaves a dirty tree is a failed task: quarantine it.
- Check that state against the task's **allowlist of files**. Any path outside it, or any commit beyond the expected count, fails the task — an out-of-scope edit that happens to pass tests is still not what the plan asked for.
  This is a **preliminary** path-and-count gate, not scope enforcement: it cannot see an unrelated hunk bundled into an expected commit inside an allowed file. Read the diff hunk by hunk and require each one to trace to the assigned plan task; reject any hunk that cannot be accounted for.
- **Check for under-delivery, not just over-delivery.** Excess commits fail the task, but so does a run that quietly did less: require the *exact* expected commit count, and walk every acceptance criterion and planned test in the task, confirming each appears in the diff and the transcript. One valid red→green transcript proves one test moved — not that a multi-case task was finished. Green project gates cannot detect a case that was never written.
- Re-run the tests and the type-checker in the worktree yourself. Never accept the run's own report that they passed; a status line is not an artifact.
- Confirm the red-phase transcript is actually present and shows a real failure. Absent evidence, the task is unverified regardless of what the final tree looks like.

**Reviewing Codex-authored code — the independence rule, made operational.**
Record the author and the SHA range of every task as you go (`task → author → START_SHA..END_SHA`).
A range is converged only when reviewed by the party that did **not** write it: Claude reviews Codex-authored ranges, Codex reviews Claude-authored ranges.
So on a mixed branch, step 7's Codex pass **cannot** be the verdict for the whole diff — it covers only the Claude-authored ranges, and a Claude review artifact must cover each Codex-authored range.
Treat a Codex verdict over its own range as no verdict at all; that is the one substitution that turns the entire loop into theatre.

**SCHEDULE that Claude review BEFORE the merge, not at close-round after it.**
`close-round` is the gate that NOTICES an unreviewed Codex range, and it runs after the branch has already landed, so a plan whose tasks are Codex-authored must name the Claude review of each such range as a numbered step of the plan itself, sitting between the last `--write` and the project's merge gate.
Record the range with `loop.py range` as each task ends and launch the review lens against that sha straight away: the micro-review reads a COMMITTED sha, so it costs no serial wall-clock against the remaining tasks.
A round that discovers at close time that a Codex range was never reviewed has two bad options left — merge unreviewed, or review a commit that is already on the default branch — and the second one still shipped first (measured 2026-11-25, arc a private project's id: eight Codex `--write` tasks reached a merge with their Claude review scheduled only at close-round).

**The ledger must be complete, or it proves nothing.** Before converging, check it against `git rev-list $BASE..$HEAD_SHA`: every commit is claimed by exactly one range — no gaps, no overlaps. Review fixes, cleanup commits, merge and conflict resolutions are commits too and need an author like any other; they are the ones that habitually go unrecorded and then inherit the wrong reviewer by default. A commit that no range claims is unreviewed by construction, whatever the round said. If a single commit genuinely has mixed authorship, split it or re-review the whole of it with the party that wrote neither half.
