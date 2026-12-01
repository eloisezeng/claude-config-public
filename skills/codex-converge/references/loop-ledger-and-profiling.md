# Keeping the loop short (1 of 2) — the preflight gate, cadence gate, finding outcomes, ledger and profiler

> Part of the `codex-converge` skill: `~/dotfiles/claude/skills/codex-converge/SKILL.md` says which stage reads this file.
> Every script path below (`$SKILL/run-codex.sh`, `loop.py`, `mutate.py`, `profile-loop.sh`, `review-output.schema.json`) is relative to the skill directory `~/dotfiles/claude/skills/codex-converge`, not to this `references/` folder.
> A section named in the text ("Keeping the loop short", "Who implements", "Encode constraints as guards", "the gate above/below", "the preflight above") is located by the section index in SKILL.md; "above" and "below" mean the order of that index.

("The gate above" in the next paragraph is "Convergence definition — one gate" in SKILL.md.)

## Keeping the loop short — efficiency rules

The gate above defines *when* you are done; these rules keep the number of rounds it takes small.
They were extracted from a real loop that ran 30+ rounds, roughly half of them grinding a single validator family one finding at a time.

**The first round is priced before it is bought — the profiler is one increment late by construction.**
`loop.py` refuses a round-1 `review`, `write` or `mutant` launch in an arc with no `preflight` record on the ledger, and the record is derived, never a name: an arc whose paid jobs all predate the gate is grandfathered, while a job that was refused the lock spent nothing and grandfathers nothing.
That closes the hole this section otherwise leaves open — everything below measures a loop that is already running, so a loop that should never have been launched in that shape reads perfectly healthy at every boundary.

**The preflight prices the first round; the cadence gate prices the hundredth cheap one.**
`GATED_KINDS` deliberately waves `vitest` / `tsc` / `ci` through, on the grounds that one scoped run is not a process commitment — which is true of one run and false of the twenty-fifth.
A gate keyed on KIND is structurally blind to a wrong RATE: every instance passes the per-instance question while the AGGREGATE is the bill.
So `loop.py` also refuses the THIRD **whole-project** run of any of those kinds in an arc until `loop.py cadence --arc "$ARC" --kind <k> --remaining <N> --each '<measured cost of one run>'` names one of two things.
Either `--schedule` — what actually MOVES, and batch / background / cap / drop is the shape it insists on, because making each instance marginally cheaper preserves the defect at a discount and reads as progress while doing it.
Or `--fixed-by`, naming the project rule that fixes the rate: that is an accepted answer, not an escape hatch — the cadence is then not yours to lower, and the saving has to come from somewhere else.
The refusal prices itself from the ledger's own recorded `span_s`, so it hands you a measured count rather than a feeling; runs 1 and 2 are free, because the rule is to profile what you will run more than twice, not what you ran once.
A **scoped** run — eight files or fewer, the `light` CPU class `loop.py` already computes — is exempt in both directions: it never counts toward the rate and is never refused by it.
That is the whole difference between a gate and a nuisance, and it is not a courtesy: running the changed test files after each edit is the pattern this skill asks for, so a gate that priced it as waste would only teach you to route around the gate.
The bill was never the scoped run; it was the whole-project repeat.

**Every finding of a round owes exactly ONE recorded outcome, and `close-round` refuses without it.**
This is new machinery and it will stop your round if you have not read this paragraph: `python3 "$SKILL/loop.py" close-round` now derives the round's finding set from the verdict files its own review jobs wrote — a finding's id is `<lens job name>#<index in that verdict's findings array>` — and refuses to close while any of them has no row in `<arc>/outcomes.jsonl`.
**THE JOB NAME IS NOT THE TRACK**: an attributed launch that passes no `--name` is named `<track>-r<round>`, so the ids of a three-lens round 1 are `correctness-r1#0`, `lifecycle-timing-r1#2` and so on — never `correctness#0`. Recording the bare track spelling writes rows that close nothing: `close-round` reports them as `N outcome row(s) name no finding this round reported`, keeps them, and still refuses with `N of N finding(s) carry no outcome` naming the real ids, so read THOSE ids out of the refusal and re-record (measured 2026-11-14: 18 findings recorded twice over for want of one suffix).
File each one with

```bash
python3 "$SKILL/loop.py" finding record --arc "$ARC" --track T --round N \
  --id '<lens>#<index>' --severity high --file src/pay.ts --line-start 10 --line-end 20 \
  --outcome fixed --note 'what happened to it'
```

`--outcome` is one of six and nothing else: `fixed`, `reviewer was wrong`, `intentional`, `didn't matter`, `deferred`, `not reachable`.
A byte-identical retry appends nothing; a second row claiming anything different for one finding is REFUSED, because the store's claim is exactly one outcome per finding.
A round with twenty-eight findings therefore owes twenty-eight calls, so script the loop rather than typing them — `loop.round_findings(loop.ledger_read(arc), track, rnd)` hands you the ids.
`loop.py finding report --arc "$ARC"` counts them by kind, by severity and by round, reading the rows and never a value a run returned, and every report says in words that its counts begin at the first round after this shipped.
A grading run's own result is persisted separately by `loop.py run-summary record`, and `loop.py run-summary baseline` either returns the most recent one or refuses naming the arc — it never hands back an empty summary, because the keep rule's like-with-like gate would pass vacuously over one.

**Profile the loop at EVERY round boundary — the launcher now refuses to skip it.**
Every review or `--write` launch is attributed (`--arc DIR --track T --round N`) and runs through `loop.py`, which writes an exact per-job ledger (`<arc>/jobs.jsonl`: requested / started / ended, queue wait, CPU class, tree state, exit code) and holds two locks.
The per-tree lock is shared by readers and exclusive for a `--write`, so a write waits for the reviews reading that tree and a review never starts on a tree mid-edit; a read-only job whose tree changes underneath it anyway exits 5 and quarantines its verdict as `<out>.tree-moved` (the fail-open the old SHA assertion gave you, now mechanical).
The machine-wide CPU lock serialises wide vitest / tsc / full-suite runs (exclusive), lets scoped test files share it, and is not taken at all by model reviews or `--write` runs — so reviews overlap implementation for free while the suites that used to fight each other cannot.
**Do not make a review wait for an unrelated write — freeze the SHA and read that.**
`python3 "$SKILL/loop.py" snapshot --arc "$ARC" --track T --round N --repo <any worktree> --sha <SHA>` prints a detached worktree at `<arc>/wt/<sha12>`, created once and reused.
A review pointed at that path holds the lock on a tree nobody writes, so it overlaps implementation on the real worktree instead of queueing behind it — this is the whole of lever L1, and it is why a round's three lenses launch in parallel rather than in sequence.
**L1 reads SOLO wait — one blocking call with an idle machine behind it — not merely "a wait with no non-wait beside it".**
Two lenses overlapping is the state L1 asks for, so a fully parallel panel must read quiet or the lever is telling you to land the fix you just landed.
Measured on this skill's own arc: round 2 ran three lenses concurrently for 19m28s and the earlier predicate still reported TRIGGERED at 100%; under the solo rule the same round reads 7m32s (39%) and goes quiet, and that 7m32s is the real tail — the last lens still running after the other two finished, with nothing left to overlap it with.
It does not weaken the tree-moved check: the snapshot is still snapshotted and compared, so a lens whose frozen tree is disturbed still exits 5 and quarantines its verdict.
The snapshot is taken and compared while the tree lock is HELD, so a writer that merely finished while a reader was queued is the tree the reader reads, not a "move" that quarantines a good verdict.
`--prune` removes them when the arc is done.

Run scoped tests through it too: `python3 "$SKILL/loop.py" run --arc "$ARC" --track T --round N --kind vitest --tree "$WORKTREE" -- npx vitest run <changed test files>`.
It counts the `Test Files` / `Tests` summary lines and fails CLOSED (rc 5) on the zero-file or zero-test run that vitest itself exits 0 on; a wide run (no file arguments, or more than 8 files) is refused (rc 4) unless declared a checkpoint (`--checkpoint "pre-merge"`), and `--affected BASE` derives the file list from `git diff --name-only` and escalates to a checkpoint by itself when a config file moved.
`--no-capture` is REFUSED for `--kind vitest` (rc 2): the zero-test gate is read out of the child's output, so suppressing the capture would turn vitest's exit 0 on a name filter that selected nothing back into a green.
Route mutation testing through `mutate.py --arc "$ARC" --track T --round N` — it shares the ledger and the light CPU lock, turns a `-t` that matched nothing into MISARMED instead of a green, and never arms a mutant in the tracked tree.
It takes the SAME round-locked admission transaction as `loop.py run`, so a battery cannot execute against an already-closed round (rc 6) or land its events after a `close-round` has snapshotted the ledger; round 1 therefore needs the preflight on record like any other paid job.
The attribution tuple is all-or-nothing: `--arc` with no `--round` (or any other partial spelling) is a usage error (rc 4), because the old behaviour was to run the whole battery unledgered and unGATED while LOOKING addressed, with its wall-clock landing in the unexplained-gap bucket.
To mutate a helper that lives in the test file itself (a wait, a deadline, a fixture rule), pass the same file as `--src` and `--test` and give the module it imports with `--also-copy loop.py`; companions are placed unmutated beside the copy each round and hashed as tracked.
The copy dir holds the source under its basename and the test under ITS basename, test written second, so a basename collision between two DIFFERENT files would overwrite the armed source and report every mutant SURVIVED at exit 0 — that shape is refused as usage (rc 4), and the same-file case writes one file once instead.
At the boundary run `profile-loop.sh "$ARC" --round T:N` and paste its `timeline` and `levers` blocks into the scorecard, then `python3 "$SKILL/loop.py" close-round --arc "$ARC" --track T --round N`.
A job that ledgered a `start` but never a `child` recorded no process group, so its liveness cannot be established at all — `--abandon-unfinished` does NOT cover it (that flag abandons jobs measured dead), and the operator must name each one with `--abandon-unverifiable=<names>` after confirming by hand that it is gone; the round-close record keeps those separate from `abandoned`, because one says "we saw it die" and the other says "nobody could see, and a human asserted it".
`close-round` records which levers read TRIGGERED for that track and round, and every launcher for round N+1 of that track exits 6 until each one is dispositioned with `python3 "$SKILL/loop.py" lever --arc "$ARC" --track T --round N --id L3 --state landed|declined --note "…"`.
A lever that reads TRIGGERED is landed before the next panel launches, never listed as an option (memory `optimize-the-loop-unprompted`); a decline carries the reason into the ledger.
Gaps in the arc's wall-clock are classed from evidence only — `declared` (via `loop.py note`), `seat-blocked` / `seat-active` / `seat-silent` from the job heartbeat, else `unknown` — the profiler never names a cause it cannot show.
A wall-clock STEP is separated from real elapsed time by the offset between each job's wall and monotonic clocks, recorded at BOTH ends of every job: a step that lands while a 20-minute lens is running moves only the end offset, so a detector built from start offsets alone would bill it to the seat as work.
Such a step is reported with that job on both sides of the boundary, which is the truthful attribution — it happened while that job was what was running.
A flat artifact directory with no ledger still profiles under the old birth→mtime heuristics, and every such artifact is reported UNATTRIBUTED (lever L7).
The profiler's own fail-opens remain: a span read as "the suite got slower" is usually two runs contending for one machine — L4 names the overlapping jobs, so rerun the slow one ALONE before touching compiler or test config — and the one thing the scheduler cannot lock is a vitest run that codex launches inside a `--write` job.
