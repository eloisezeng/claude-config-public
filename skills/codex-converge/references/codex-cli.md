# The Codex CLI — launcher, scoping and output contract

> Part of the `codex-converge` skill: `~/dotfiles/claude/skills/codex-converge/SKILL.md` says which stage reads this file.
> Every script path below (`$SKILL/run-codex.sh`, `loop.py`, `mutate.py`, `profile-loop.sh`, `review-output.schema.json`) is relative to the skill directory `~/dotfiles/claude/skills/codex-converge`, not to this `references/` folder.
> A section named in the text ("Keeping the loop short", "Who implements", "Encode constraints as guards", "the gate above/below", "the preflight above") is located by the section index in SKILL.md; "above" and "below" mean the order of that index.

## The Codex CLI (the independent second opinion)

- Headless run: `codex exec -s read-only -C <dir> - < prompt.txt` (read-only for review/critique; pipe the prompt via stdin). `-s` is short for `--sandbox`.
- When working in a worktree, ALWAYS pass `-C <worktree-path>` so Codex reviews the right checkout, not the main working tree (this is a common silent mistake).
- Capture the final answer with `-o <file>` (short for `--output-last-message`) and redirect full logs to a separate file. Write `-o` to a path **outside the reviewed tree** so review artifacts never pollute the diff being reviewed. (`-o` is written by the host CLI, not by the sandboxed model, so `-s read-only` does not prevent it.)
- **Run every `codex exec` through the watchdogged launcher shipped with this skill**, `~/dotfiles/claude/skills/codex-converge/run-codex.sh`. `codex exec` wedges often enough that an unguarded call will eventually hang a whole round — and nothing in the Codex plugin replaces this: its only timeout is on the status poll, not a kill-and-retry on a wedged run.

```
SKILL=~/dotfiles/claude/skills/codex-converge
ARC="$CLAUDE_JOB_DIR/tmp"   # one directory per arc holds the ledger; TRACK is the lens, ROUND the panel number
"$SKILL/run-codex.sh" --policy-version 2026-09-11-reachability-gate-v1 --arc "$ARC" --track "$TRACK" --round "$ROUND" "$ARC/$TRACK-r$ROUND.prompt.txt" "$ARC/$TRACK-r$ROUND.verdict.json" "$ARC/$TRACK-r$ROUND.run.log" "$WORKTREE" \
  -p sol --output-schema "$SKILL/review-output.schema.json"
```

Its contract is `run-codex.sh --policy-version 2026-09-11-reachability-gate-v1 [--write] (--arc DIR --track T --round N [--name NAME] | --one-off) <prompt-file> <out-file> <log-file> <workdir> [codex-args...]`.
Attribution is mandatory: an unattributed launch exits 2 before touching codex, because it would be unscheduled and unprofiled.

**Give every run its own `<out-file>` and `<log-file>`, derived from the arc, track and round — never a fixed `/tmp/cc-verdict.json`.**
The launcher truncates the log at the start of each attempt and renames the verdict into place at the end, so two runs sharing a pair of paths destroy each other's evidence: the second truncates the first's log mid-run, and whichever finishes last overwrites the other's verdict, leaving a caller reading a verdict about a range it never asked about.
Since the parallel-lens panel runs three reviews at once, shared paths are the normal case rather than the exotic one.
This is now enforced — the launcher takes an `mkdir` lock on each path and refuses a second run aimed at either, and refuses outright if the two paths are the same file.
`CC_ARC` / `CC_TRACK` / `CC_ROUND` in the environment also count, and the arc defaults to `$CLAUDE_JOB_DIR/tmp`; `--one-off` is for a single call outside any arc (the `codex-opinion` skill uses it).
An attributed launch re-executes itself under `loop.py run`, which ledgers it in `<arc>/jobs.jsonl`, takes the tree lock, and refuses (rc 6) while the previous round of that track is unclosed or has a TRIGGERED lever nobody has dispositioned — see "Keeping the loop short".
**Closing that round refuses in turn until EVERY finding in it carries an outcome** (`loop.py close-round` names the ones that do not; record each with `loop.py finding record --track T --round N --id '<lens job name>#<index in that verdict's findings array>' --severity … --file … --line-start … --line-end … --outcome 'fixed|reviewer was wrong|intentional|didn't matter|deferred|not reachable' --note …`). So the chain a later panel actually waits on is **outcome per finding → close-round → gate**, and a session that fixed everything and recorded nothing cannot launch the next panel. Budget it at fix time rather than discovering it when the panel is due: measured 2026-11-14, a three-lens round's 13 findings had to be recorded one call at a time before panel 2 could start.
The version handshake is a fail-closed session refresh: when this review policy changes, increment
the version in both files (the skill text, which carries it in `references/codex-cli.md` and `references/stage-6-execute.md`, and `run-codex.sh`). A session holding old instructions cannot launch another round; the
launcher tells it to re-read SKILL.md and every file under `references/` and acknowledge the current version. It cannot alter a
review process already in flight, so apply the new policy starting with that process's result.
It supplies exactly one `-s` — **never pass your own** — plus `-C <workdir>`, `-o <out-file>` and stdin-piping; everything after `<workdir>` is passed through to `codex exec`, which is where the profile and schema go.
It kills a run whose log has been idle 150s (600s with `--write`; `RUN_CODEX_POLL` and `RUN_CODEX_IDLE_WINDOW` shorten both, which exists so the watchdog can be tested in seconds rather than never), clears the output file before each attempt, and exits non-zero unless a non-empty verdict landed.

Sandbox and retries depend on the mode, and the defaults below apply **only without `--write`**:

| Mode | Sandbox | Attempts |
| --- | --- | --- |
| default (reviews) | `read-only` | up to 3 |
| `--write` (implementation) | `workspace-write` | exactly 1, then quarantine |

Keep `<out-file>` and `<log-file>` outside the reviewed tree.

### Scoping the review to the right code

`codex exec review` takes `--base <BRANCH>`, `--commit <SHA>`, `--uncommitted`, `--output-schema <FILE>` and `--json`.

Always scope the final review with `--base $BASE` using the SHA pinned at setup.
**Never** finish a round on `--uncommitted` after the plan's atomic commits have landed: it reviews only staged, unstaged and untracked changes, so it will come back clean without ever reading the implementation.
Reserve `--uncommitted` for work deliberately left uncommitted.

**Commit or stash everything before the final review, then pin `HEAD` for the round** (`HEAD_SHA=$(git rev-parse HEAD)`).
A dirty tree means the range `$BASE...$HEAD_SHA` is not the change, and no verdict about it is trustworthy.
**Emit the SHAs per round from live `git rev-parse`, never from a reused prompt fragment.**
A stale HEAD baked into a shared facts/ledger block silently voided a whole round — all three reviewers obeyed the stale contract over the fresh task line and reviewed the previous range.
The `reviewed.head` echo check below is the tripwire; treat a mismatch as a failed round, and never skip it on an "obviously fine" round.

### Enforcing the output contract

Pass the vendored schema so the CLI enforces the shape, instead of the prompt merely requesting it:

```
SKILL=~/dotfiles/claude/skills/codex-converge
ARC="$CLAUDE_JOB_DIR/tmp"   # one directory per arc holds the ledger; TRACK is the lens, ROUND the panel number
"$SKILL/run-codex.sh" --policy-version 2026-09-11-reachability-gate-v1 --arc "$ARC" --track "$TRACK" --round "$ROUND" "$ARC/$TRACK-r$ROUND.prompt.txt" "$ARC/$TRACK-r$ROUND.verdict.json" "$ARC/$TRACK-r$ROUND.run.log" "$WORKTREE" \
  -p sol --output-schema "$SKILL/review-output.schema.json"
```

The schema requires `reviewed` (`base`, `head`, `files[]`), `verdict` (`approve` | `needs-attention`), `summary`, `next_steps`, and `findings[]` where each finding carries `severity` (`critical|high|medium|low`), `title`, `body`, `file`, `line_start`, `line_end`, `confidence` (a **number 0–1**, not an enum) and `recommendation`.

The `reviewed` block exists because a schema-valid clean verdict is otherwise unfalsifiable: `findings: []` proves nothing about what was read.
State `$BASE` and `$HEAD_SHA` in the prompt, require them echoed back, and check the round yourself:

- `reviewed.base` and `reviewed.head` are **non-null** and equal the SHAs you pinned — otherwise the reviewer looked at a different range. They are nullable so the same contract serves document reviews of a spec or plan; at the diff stage a `null` is itself a failed round.
- `reviewed.files` covers `git diff --name-only $BASE...$HEAD_SHA` (plus `git ls-files --others --exclude-standard` if any untracked file is part of the change). Any changed file missing from the manifest fails the round.
- At the spec and plan stages there is no diff to compare against, so name the expected document paths in the prompt and check `reviewed.files` contains them. The schema enforces only that the list is non-empty (`minItems`); **uniqueness and correctness are yours to check** — reject duplicate entries, and confirm it names the *right* files.
- Each finding's `line_start <= line_end`, and both land inside the cited file. The schema bounds them only at `>= 1`, so a reversed or out-of-range span validates while pointing at nothing.
- `verdict` and `findings` agree. The schema cannot express this — OpenAI's structured-output mode has no cross-field conditionals — so a response saying `approve` alongside a `critical` finding is schema-valid and has been produced in practice. **Trust `findings`, not `verdict`**; that combination is a contradiction and fails the round.

**If you edit the schema, obey OpenAI's structured-output rules or every round 400s.**
Each object needs `additionalProperties: false`, and `required` must list **every** key in `properties` — there is no optional property.
Express "may be absent" as a nullable type (`"type": ["string", "null"]`), never by leaving the key out of `required`.
Not every JSON Schema keyword is accepted either.
Verified against this CLI on 2026-08-03: `minItems` and `minLength` are permitted; **`uniqueItems` is rejected** (`400 ... 'uniqueItems' is not permitted`).
There are also no cross-field conditionals (`if`/`then`/`allOf`), which is why the verdict-vs-findings consistency check has to live in the caller.
Any such mistake yields a `400 invalid_json_schema`, which the launcher reports on the first attempt without retrying — read the message rather than assuming the model failed.

This schema is for **this skill's own `codex exec` prompts**.
Do not pass it to `codex exec review` — the built-in reviewer emits its own contract and does not know about `reviewed`.
Run the built-in `codex exec review --base "$BASE" --json` as a *complementary* second opinion under its own shape.

Treat **any** of the following as a failed round, not as a pass: non-zero exit from the launcher, missing or empty output file, JSON that does not parse, JSON that does not validate against the schema, or a `reviewed` block that fails the checks above.
A round that produced no parseable, scope-checked verdict has produced no evidence of anything.

### What to take from the `codex:*` plugin — and what not to

Take the **XML prompt blocks** (`codex:gpt-5-4-prompting`).
Structure each Codex prompt as `<task>`, then the blocks the stage needs: `<structured_output_contract>` always; `<grounding_rules>` for review and research; `<verification_loop>` and `<completeness_contract>` for debugging and implementation; `<action_safety>` for any write-capable run.
Add a `<verified_environment_facts>` block listing what you have already probed, with an instruction not to re-report those as findings — it stops rounds being spent re-litigating settled facts.

Do **NOT** route convergence rounds through the `codex:rescue` subagent.
Its contract is a pure forwarder: exactly one `task` call, stdout returned unchanged, explicitly barred from calling `review` / `adversarial-review` / `status` / `result`, and barred from inspecting the repo.
It cannot take `-C <worktree>`, so it would review the wrong checkout — the exact silent failure this skill warns about — and it defaults to `--write`, which is wrong for a review pass.
`codex:rescue` is for handing Codex one self-contained task, not for running this loop.
