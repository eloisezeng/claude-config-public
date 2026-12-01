# Keeping the loop short (2 of 2) — round strategy: remedy shape, panels, census, deltas, deferral

> Part of the `codex-converge` skill: `~/dotfiles/claude/skills/codex-converge/SKILL.md` says which stage reads this file.
> Every script path below (`$SKILL/run-codex.sh`, `loop.py`, `mutate.py`, `profile-loop.sh`, `review-output.schema.json`) is relative to the skill directory `~/dotfiles/claude/skills/codex-converge`, not to this `references/` folder.
> A section named in the text ("Keeping the loop short", "Who implements", "Encode constraints as guards", "the gate above/below", "the preflight above") is located by the section index in SKILL.md; "above" and "below" mean the order of that index.

**Read each round by REMEDY SHAPE, and leave the document stage when the findings turn code-shaped.**
A finding is **code-shaped** when discharging it means writing a function, a case table or a test-matrix row — "this rule has no implementable signature", "this matrix covers one of three kinds", "this named mutant survives".
It is **document-shaped** when discharging it changes what the design DECIDES — a wrong ordering, a missing failure branch, a claim about existing behaviour that is false.
Tally both counts in the dispositions ledger beside the severity scorecard.

Once a round is majority code-shaped, the document has run out of prose-answerable questions: stop the panel and implement.
Code-shaped findings resolve in minutes at the keyboard and are proven by a test going red; in prose they resolve into wording the next lens re-opens, one sibling site at a time.
Measured 2026-09-01 on an alerting spec: five document rounds, zero lines of code, and round 5 returned one signature finding plus two test-matrix findings that the first implementation commit would have settled for free — while round 4's own FIX minted round 5's blocking HIGH.
An extra prose round is not merely slow; past that point it manufactures defects.

**This does not weaken the gate above.** Those HIGHs are not deferred and not adjudicated away — they are re-typed as implementation tasks and discharged in the SAME commit as the code they describe, which is a stronger disposition than a spec edit promising them.
Group them by shape first: "a named matrix covers only one of N kinds" at two sites is ONE class, so fix the class.

**`--write` serializes per TREE, not globally.**
The one-run-at-a-time, nothing-else-dirties-the-tree constraint is a property of the worktree the launcher checks, so independent tracks touching disjoint files have no reason to queue behind each other.
Give each track its own linked worktree and run their implementations concurrently, committing with `-o <paths>` while siblings are live.
Measured on the same lane: three tracks with disjoint file sets ran strictly sequentially for no reason but a shared cleanliness check.
Read-only review lenses never had this constraint — keep running them panel-wide.

**But do NOT fix the first verdict's findings while the rest of the panel is still reading.**
Readers do not block each other, so "panel-wide" is right — and YOU are a writer.
Editing the reviewed artifact the moment the first lens lands moves the tree under every lens still
running, each of which then exits 5 and quarantines a complete verdict it had already written.
Measured 2026-10-27 on a 594-line plan: `plan-trace` landed first, its three findings were fixed at
once, and `plan-correct` (6m31s) and `plan-tests` (8m29s) both finished with `rc=0` children and
verdicts written on attempt 1, then had BOTH envelopes quarantined `TREE MOVED` — HEAD never moved
(`b9525e88ed6c→b9525e88ed6c`), only the content.
The round was recoverable without re-running anything, because a quarantined envelope is a statement
about PROVENANCE and the findings inside it are claims you must reproduce by hand anyway.
Recovering it is still a cost nobody needed to pay, so the rule is: wait for the LAST lens to exit,
then fix the round as one batch.
An untracked artifact is the sharp case, since it moves the tree with no commit to notice.

**Ship the independent slice rather than the whole document.**
When a spec has two halves joined only by a shared dependency and every blocking finding sits in one half, split at the seam and ship the clean half now.
Measured: a disk-headroom alert (a probe, two thresholds, two templates) sat blocked for rounds behind the agent-health half that owned every HIGH — and it was the half the operator could act on soonest.

**Detect the enumeration treadmill.**
When consecutive rounds concentrate their findings in one family (textual money forms, Unicode digit tricks, encoding variants), the reviewer is winning a game that fixing instances cannot close.
Stop fixing instance-by-instance: give the family a generated corpus (next rule), and raise whether the contract itself should change — an allow-list beats a deny-list wherever a safe fallback makes over-rejection free.
That is a spec question to adjudicate, not another round.
When the treadmill is a guard or assertion rather than a textual family — measured: a scale guard that went regex → column metadata → +text → +comment stripping → TEMP VIEW, and a transaction assertion bypassed 7 distinct ways — the exit is to assert the PROPERTY instead of the SHAPE: read the engine's own statement trace rather than wrapping JS methods; assert the builder observed post-interleaving state rather than that the trace looks right.
Shape assertions invite bypasses forever.
Where no property-level assertion exists, accept the limit, record it in the spec with its reason, and stop paying for it.

**Give machine-checkable families to a generator, not the reviewer.**
Any family whose membership is enumerable by code — currency and sign forms, Unicode digit blocks, spacing/grouping variants, spelled numbers, date formats — gets a programmatic adversarial corpus wired into the test suite as property tests.
The reviewer's job then shrinks to auditing the generator's coverage once, instead of imagining one bypass per round.
A frontier model at `xhigh` is the most expensive fuzzer money can buy; a script fuzzes better and permanently.

**Close a region with a census, then declare the NEXT panel its last.**
When three consecutive rounds land their findings in one region, the rate is falling but it is not converging — measured 2026-09-01 on a shelf-draft validator: rounds 3–6 all hit one Unicode fold pipeline, findings 15→10→14→9→7→6, each round's fix minting the next round's boundary case.
Stop dispositioning that region one finding at a time.
Enumerate its input space by code (every assigned code point, every enum value, every call site), derive the accepted and refused sets FROM THE CODE, pin both directions in the test, record the rule and its boundaries in the spec, and write in the scorecard that the next panel is the last for that region.
After it, a finding inside the region is dispositioned against the census: a member the census admits by rule is DECLINED with the rule cited; a member the census missed is a census bug, so fix the census, not the instance.
`enumerate-recurring-defect-classes` says trigger on the second repeat; the census is what the trigger produces, and the "last panel" line is what stops the region absorbing rounds 7, 8 and 9.

**Overlap the stages that read a frozen sha.**
The micro-review of a fix diff reads a COMMITTED sha, and Phase C mutation runs on a COPY of the tree; neither waits on the other.
Commit the fix, launch the micro-review lens against that sha in a second linked worktree, and run Phase C in the working worktree meanwhile.
The one real serialisation is never editing tracked files while a lens or a mutation run is reading them — the harness's sha256 assert fails the run if you do, which is the guard working.

**Reuse the round mechanics instead of rewriting them each arc.**
`mutate.py` beside SKILL.md is the mutation harness: a mutants JSON in (`label`, `old`, `new`, `expect: killed|survived|unobservable`, `test`), one line per mutant out (`KILLED`/`SURVIVED`/`MISARMED` against its expectation), armed only on a copy, with `--census 'REGEX=N'` as the completeness guard for an enumerated class and sha256 asserts on the tracked files.
A mutant is only as good as its ANCHOR, and an anchor rots the moment the code under it is rewritten: 0 matches means the mutant arms nothing, 2+ means it rewrites every site so the kill no longer isolates the line the label names.
`loop.stranded_mutant_anchors` is that rule as a pure function, checked over every battery by `loop_test.py` in milliseconds, so a rewrite that strands a mutant reddens on the next unit run instead of surfacing as MISARMED forty minutes into a battery.
It is a checkout-only check — inside a mutation copy there are no batteries to scan, so it SKIPS visibly rather than passing, and section 12c of `tests/codex-loop.test.sh` pins that an in-repo run really ran it.
Give every `expect: killed` mutant a `test` naming the test that must kill it — it becomes vitest's `-t` filter, turning a 9-mutant round over a 52-test file from 468 test executions into 9, and pinning WHICH test kills the mutant rather than accepting a kill by any neighbour. A filter that selects no test is MISARMED, never SURVIVED (vitest exits 0 on a zero-match `-t`, which would read every `killed` expectation as satisfied).
Give it a copy dir unique to your session, and expect the census to correct you: on its first run it refused a site count of 13 carried from memory — the code had 12.
Write one `make-prompts.py` per arc at round 1, parameterised by round number, HEAD and the previous round's results, and re-run it each round; hand-editing three lens prompts per round costs wall-clock comparable to a lens run.
Surface the human-gated ship steps (an inbox card whose approval releases N of the affected items) at the FIRST green, not in the final report — the human's clock runs in parallel with the loop's only if you start it.

**After a clean full sweep, review deltas.**
Once a full-range round has come back clean, scope the next rounds to the fix commits (`<last-clean-swept-HEAD>..HEAD`) plus a fixed invariant checklist, at full reviewer strength.
Run a full-range sweep every few delta rounds so drift in untouched files is still caught.
The final confirming round that closes the gate always reviews the full pinned range and always includes a WHOLE-DIFF lens — twice on measured builds, three clean narrow lenses were followed by a whole-diff pass finding a real regression.
Delta scoping accelerates the middle of the loop, never the gate itself.

**Prefer a panel over a chain.**
When the range is large or rounds keep producing findings, run several reviewers in one round with distinct lenses — money, lifecycle, concurrency, Unicode/i18n, schema — union and dedupe their findings, fix once, then run one confirming pass.
Lens diversity finds more per round than the same reviewer re-run serially, and it converts many fix→review round-trips into one.
Each lens run still echoes and validates the pinned range like any other round.

**Use the deferral dispositions deliberately.**
The severity table above already permits deferring `medium`/`low` findings with a written reason; use that on purpose instead of spending full rounds polishing them, especially when a human approval gate stands between the artifact and the outside world.
`critical`/`high` still block exactly as the table says — this changes the cost of the tail, not the bar.

**Mechanics that waste wall-clock.**
Launch panels and `--write` runs as tracked BACKGROUND jobs — a foreground shell timeout kills the codex child, and ~20 minutes were once spent polling a run that had been dead the whole time.
Never conclude from a status line: a run-level CI `conclusion: failure` whose job shows `runner_name: ""` means the tests never ran (an Actions outage), not a red build.
And grep verdict files for the assertion text itself, not a generic word like "Tests" — a filtered grep once hid a present transcript and nearly caused the work to be re-run.
