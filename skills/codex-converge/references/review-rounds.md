# Stage 7 and every review panel — parallel lenses, who writes the fix, regression mode

> Part of the `codex-converge` skill: `~/dotfiles/claude/skills/codex-converge/SKILL.md` says which stage reads this file.
> Every script path below (`$SKILL/run-codex.sh`, `loop.py`, `mutate.py`, `profile-loop.sh`, `review-output.schema.json`) is relative to the skill directory `~/dotfiles/claude/skills/codex-converge`, not to this `references/` folder.
> A section named in the text ("Keeping the loop short", "Who implements", "Encode constraints as guards", "the gate above/below", "the preflight above") is located by the section index in SKILL.md; "above" and "below" mean the order of that index.

7. **Codex ↔ Claude review each other's work — till convergence.**
   Claude runs `superpowers:requesting-code-review`; Codex runs an independent review of the diff, scoped `--base $BASE`, at `-p solx` when the diff touches security, money, migrations, or schema.
   If any range on this branch was Codex-authored, the Codex pass does not speak for it — see the independence rule in "Who implements"; those ranges need a Claude review artifact of their own.
   For UI changes, ground the review in Playwright on the live page (drive the real flow as an end user would), per the user's execution-verification preference.
   Each side adversarially verifies the other's claims; apply real findings, reject false ones with reasoning.
   Loop until the gate below is satisfied from both sides.
   Run the loop with the efficiency rules ("Keeping the loop short", below) — generated corpora for enumerable families, delta scoping after a clean sweep, lens panels over serial chains — so convergence takes rounds, not days.

## Review rounds: parallel lenses, and who writes the fix

Measured over one 9-round build (2026-08-05): serial rounds with one generic prompt plateau, but
**diverse lenses keep finding real defects long after a single reviewer goes quiet**. Run each
review round as 2-4 concurrent lens-scoped prompts, not as repeated identical passes.

- **Run the NECESSITY lens first, and only on the first round of a build.** Before any lens asks
  whether the code is correct, one asks whether it should exist: *which of these components
  duplicates machinery that already exists, and what would reusing it have cost?* Give it the diff
  AND the list of comparable existing components (other executors, routes, agents). This is the only
  question that gets more expensive every round — once the code is hardened, nobody will delete it.
  Measured: seven rounds of correctness/lifecycle/money/test-quality lenses on a money path never
  once asked why it was a fourth money executor, while a design line said to reuse the third.
- Lenses that earned their place: **correctness & reconciliation**, **client state & lifecycle**,
  **test quality**, and for money/security/migrations a dedicated pass at `-p solx`.
- The **test-quality lens is the highest-yield one and the easiest to skip.** Require it to state,
  for every finding, the concrete production mutation that would leave the FULL suite green — and
  to say it ran that mutation. On the measured build it caught: an SSR test that never invoked the
  route, count assertions that passed against `${num}0`, a facet loop that ran zero assertions, a
  fixture asserted instead of the SQL actually prepared, and a disclosure whose copy was never
  rendered in any test.
- **A lens that just approved something is poorly placed to attack it.** When a fix lands for
  finding X, the next round's *other* lenses are what catch the defect the fix introduced — a
  render-phase ref mutation, a poll-starvation guard, a single-flight wedge, each introduced by the
  fix for the finding before it.
- **Do not stop on small numbers.** On the measured build, correctness returned 0 findings twice
  and then a HIGH on the next round. Stop only on a genuinely clean round, then confirm.
- **Two structural columns belong in the scorecard beside severity, and both are one command.**
  (a) *throws-added vs types-added* in the round's fixes — a mostly-throws round deferred the design,
  so spend the next fix on the shape (see "…then encode the guard in the SHAPE").
  (b) *fixes-per-file across the arc* —
  `git log --grep='^fix(<arc>)' --pretty=%H | while read c; do git show --stat --format= --name-only $c; done | grep -v '\.test\.' | sort | uniq -c | sort -rn | head -3`.
  A non-test file taking **>40% of the arc's fixes is a structural finding**, not a hot spot: it has
  fused the decision with the IO, so a scenario is the only way to reach any of its rules and each
  round finds one more combination in it. Extract the pure decision in the same round as that file's
  next fix, and argue it with the count — "15 of 28" is an argument, "this file feels big" is not.
- **Keep a written round scorecard: total findings and HIGHs per round, with the `profile-loop.sh`
  timeline and levers pasted beside it (see "Keeping the loop short").** A round returning only
  LOWs is a stop (use the deferral dispositions), not "one more pass". A FLAT rate over 3+ rounds
  (measured on a 12-round build: 5,6,4,4,4,6 findings / 2,2,1,1,1,2 HIGHs — no trend) means
  grinding has reached equilibrium: your fixes add reviewable surface as fast as the panel consumes
  it. Stop, or replace the patched region with one deliberate rewrite reviewed whole; never predict
  that the next round is clean. And a clean LENS is not convergence — lifecycle returned approve
  four rounds running, then produced a genuine HIGH.
- Carry a SPECIFIC `do NOT re-report` list into each prompt — each entry names the finding AND the
  reason it is settled; vague lists burn rounds re-litigating.

### Who writes the fix

Codex writes the fix for its own finding BY DEFAULT when the finding is mechanical (`run-codex.sh
--write`, linked worktree, one finding per run), and Claude then reviews that diff — the
independence rule holds, inverted. Run the two fix streams in PARALLEL: Codex grinds the mechanical
list while Claude fixes the judgment findings, so the fix stage pipelines instead of serializing.
Two writers cannot share one checkout — give Codex a sibling worktree on a temp branch off the
round's HEAD and have Claude merge it back (the merge commit is Claude-authored in the ledger).
Split by kind:

| Finding | Author | Why |
| --- | --- | --- |
| Mechanical, single-site — substring→exact assertion, an uncovered shape, a missing noun | **Codex** | unambiguous; a human-language round-trip adds latency and interpretation risk |
| Judgment — reject the finding, choose between designs, decide what a sentence may claim | **Claude** | needs repo history and product context, and "reject" is the right answer often enough to matter |

**…but route by the round's shape, not reflexively.** The benefit is OVERLAP; the cost per routed
fix is near-fixed (worktree + `node_modules` symlink, prompt authoring, ~10 min wall-clock, the
START_SHA gate, hunk-by-hunk diff review, mutation-verifying its tests yourself, committing and
merging on its behalf) — roughly 60–70% of writing it yourself PLUS its wall-clock, a win only when
that wall-clock hides behind judgment work you are doing anyway. And the contract is ONE finding
per `--write` run, so N mechanical findings are N SEQUENTIAL runs: on a round that is mostly
mechanical (measured: 4 mechanical + 1 judgment), Codex becomes the critical path and the split
makes the round LONGER than doing it all inline. Do it inline when it is the round's only finding,
when it is trivial (a grammar fix, a constant), or when the mechanical queue would outlast the
judgment stream. The DEFAULT stays "route mechanical to Codex" on mixed-set rounds — this is the
exception, not the reverse.

**Route by sub-task, and write the table first.** The routing UNIT is the sub-task, not the finding: write the routing table BEFORE the first fix lands, and carve each judgment finding's mechanical tail (a golden regeneration, a guard copied from an existing rule, a test scaffold) onto the Codex queue so it runs under the judgment work — the judgment stream is the critical path and it shortens only by moving work OFF it (measured 2026-09-01, your-module r1: 17 accepted, 7 mechanical ones ran on Codex in parallel, then the last three judgment items each carried such a tail and ran it serially on the judgment seat). A "mirror X inline in the UI" finding is an IMPORT of the existing predicate, never a second copy (share one predicate with the backend).

Expect `LAUNCHER_EXIT=4` as normal in shared-`.git` repos: `workspace-write` cannot reach the
repo's `.git/worktrees` dir, so Codex edits but cannot commit. Quarantined ≠ failed — gate the tree
against START_SHA as usual and commit on its behalf.

Two hard rules regardless of author:

1. **Mutation-verify every FIX, not just every test.** A reviewer's *proposed* test is not a
   verified test. On one measured build, Codex proposed a layout-effect harness for a commit-phase
   race; built exactly as described, it passed with the production guard deleted (it was removed
   rather than kept as false assurance, with a comment saying the guard is deliberately untested
   and why). On another, two fixes shipped with NO test and were caught only by mutating the fix
   itself, and two tests PASSED FOR THE WRONG REASON — one because a fixture's parked run made a
   different code path file the asserted artifact, one because the guard sat where the throw does
   not happen. A mutation that does NOT kill the test is a finding about your test, never a pass.
2. **Assert the edit target exists before replacing it.** A silent no-op `replace` reports success
   from the file write, not the match — twice on the measured build a "fix" was never applied and
   the passing suite meant nothing. Fail loudly instead.

### Micro-review the fix diff before the next full panel

A fix creates the surface the next round finds: on one measured branch (2026-08-07), three separate
rounds found defects in the previous round's own fixes — including a HIGH after two consecutive
zero-HIGH rounds. So when a round's fixes land, do not go straight to the next full panel: run one
fast counter-party pass over just the fix commits (`<prev-round-HEAD>..HEAD`; `-p sol`
when the fixes touch money, lifecycle or migrations), fix what it finds, and only then launch the
panel. The panel then confirms instead of discovering, and a fix-induced defect costs a micro-loop,
not a whole round. Scope it to the commits that have not yet had a counter-party review — the
Claude-authored judgment fixes; a Codex-authored fix was reviewed hunk by hunk at merge and needs
no second pass, so a round whose fixes were all mechanical goes straight to the panel. Scope discipline: the micro-pass supplements the full-range rounds — it never
substitutes for the confirming full-range round that closes the gate, and its reviewer must never
be the fix's author.

### Freeze discovery before regression review

The first whole-range implementation audit is **discovery mode**. Save its deduplicated findings,
the user's locked decisions, and the reviewed HEAD in the progress ledger before applying fixes.
Every corrective pass after that is **regression mode** until the fixes are clean:

- Review only `<previous-reviewed-HEAD>..HEAD` plus a named checklist of invariants the fix could
  affect. The prompt identifies the finding IDs being closed and their required regression tests.
- A regression round blocks only when a target finding remains, the fix breaks a named invariant,
  the claimed test does not detect removal of the fix, or the fix introduces a new critical/high
  defect in the same behavior family.
- A pre-existing concern outside that contract is recorded as a candidate for the confirmation
  sweep; it does not recursively widen the current round. Never hide a newly observed critical/high
  risk, but classify whether it was fix-induced before treating it as a regression blocker.
- When findings enumerate spellings, encodings, or other members of one machine-generable family,
  stop the instance loop. Add a generated adversarial corpus/property test and ask the reviewer to
  audit the family boundary once.

After regression mode is clean, run exactly one **confirmation mode** panel over the full pinned
`$BASE...$HEAD`. Confirmation may reopen the branch only for a concrete unresolved defect, not to
re-litigate a recorded product decision or accepted data outcome. A user decision is binding unless
new evidence shows its stated premise was false; reviewers classify it as `product_decision` or
`data_outcome`, not an implementation blocker.

Each review prompt declares `mode: discovery | regression | confirmation`. A regression prompt also
declares `target_findings`, `fix_range`, `affected_invariants`, `settled_decisions`, and
`out_of_scope_disposition: record_for_confirmation`. A prompt missing these fields is a discovery
prompt regardless of what it calls itself.
