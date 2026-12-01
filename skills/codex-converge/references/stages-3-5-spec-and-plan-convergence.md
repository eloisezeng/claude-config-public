# Stages 3–5 — spec convergence, the plan and its NECESSITY GATE, plan convergence (from "The pipeline")

> Part of the `codex-converge` skill: `~/dotfiles/claude/skills/codex-converge/SKILL.md` says which stage reads this file.
> Every script path below (`$SKILL/run-codex.sh`, `loop.py`, `mutate.py`, `profile-loop.sh`, `review-output.schema.json`) is relative to the skill directory `~/dotfiles/claude/skills/codex-converge`, not to this `references/` folder.
> A section named in the text ("Keeping the loop short", "Who implements", "Encode constraints as guards", "the gate above/below", "the preflight above") is located by the section index in SKILL.md; "above" and "below" mean the order of that index.

3. **Codex ↔ Claude converge on the spec.**
   Give Codex the spec (`-p terra`); ask it to find gaps, errors, missing cases, and disagreements, under the enforced schema.
   Claude addresses each point (fix or reasoned reject).
   Repeat until the gate below is satisfied.

4. **Claude writes the implementation plan — but answers the NECESSITY GATE first.**

   Before planning ANY new component, executor, route, worker, agent, table, or parallel path,
   answer these IN THE PLAN, in writing. A plan that introduces one without these answers is not
   ready to review.

   1. **What already does this, or most of it?** Name the existing machinery by file and symbol.
      "Nothing" is an answer only after a search from the REPO ROOT over EVERY prior round, stream,
      worktree and vendored tree — `git grep -il '<concept synonyms>' -- '*.py'` (plus the project's
      generated tool inventory where one exists, e.g. `make_tools_index.py --find <concept>`) — with
      the exact command AND its hit list pasted into the gate. A search scoped to the directories you
      happened to think of is not a search: measured 2026-09-05, a per-band error decomposition was
      built for the THIRD time in one repo because the gate grepped two directories and a wrong path
      and declared "no spectral or band tool exists anywhere in rounds 1–4" while round 1 held three
      band tools and round 4 a `band_profile`. Every hit is classified reuse / extend / superseded
      with the reason, before any new component is planned.
   2. **Why can't this reuse or extend that?** A concrete blocker (different lifecycle, incompatible
      contract, a gate it must not inherit), not "cleaner" or "simpler to start fresh".
   3. **Does it contradict a recorded decision or a "don't do X" constraint?** Grep the spec, the
      brainstorm and the design agreement for the thing you are about to build. A line saying
      "reuse X rather than a parallel Y" is a constraint even when it is phrased as advice.
   4. **Can the constraint be enforced mechanically?** If so, the plan includes a guard task —
      see "Encode constraints as guards" below.

   *Why this gate exists (measured, 2026-08-07→11):* a design agreement said in writing "reuse
   `hand_register` … rather than a parallel money path". A parallel money executor was planned and
   built anyway. Nobody compared the plan task to that line. The result: 18 feature commits and
   **44 review-fix commits** across seven rounds, nearly all of them re-hardening logic the existing
   executors already had. Reused code inherits its tests and its scars; new code on a money path
   buys none of that and pays for every guard again.

   Then run `superpowers:writing-plans` — a TDD, step-by-step plan with atomic commits.

5. **Codex ↔ Claude converge on the plan.**
   Same loop as step 3, against the plan.
   Add a cheap `-p luna` traceability pass: every spec line maps to at least one plan task, and every plan task traces back to a spec line.

   **Traceability is COVERAGE, not CONSISTENCY — ask for contradiction separately.** A task "build a
   parallel X" traces perfectly to a spec line "do not build a parallel X": both name X, so the
   mapping passes. Add one explicit question to the plan-convergence prompt:

   > List every plan task that CONTRADICTS a spec line, a recorded decision, or a "don't do X"
   > constraint, quoting both sides. Then list every task introducing a new component, and for each
   > state what existing machinery it duplicates and why reuse was rejected. If the plan does not
   > answer that, say so — an unanswered necessity gate is a finding, not a gap to fill in yourself.
