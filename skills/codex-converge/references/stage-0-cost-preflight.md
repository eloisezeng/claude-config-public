# Stage 0 — cost preflight (from "The pipeline")

> Part of the `codex-converge` skill: `~/dotfiles/claude/skills/codex-converge/SKILL.md` says which stage reads this file.
> Every script path below (`$SKILL/run-codex.sh`, `loop.py`, `mutate.py`, `profile-loop.sh`, `review-output.schema.json`) is relative to the skill directory `~/dotfiles/claude/skills/codex-converge`, not to this `references/` folder.
> A section named in the text ("Keeping the loop short", "Who implements", "Encode constraints as guards", "the gate above/below", "the preflight above") is located by the section index in SKILL.md; "above" and "below" mean the order of that index.

0. **Cost preflight — before the first paid launch, and round 1 is GATED on it.**
   (Distinct from the per-machine tier check above; this one is per ARC.)
   Price the arc against its RISK in writing, with `python3 "$SKILL/loop.py" preflight --arc "$ARC"`:
   `--critical-path` (what actually has to happen in order), `--parallel` (what does not, and therefore launches together),
   `--batch` (which checks share a run because they need no isolation), `--scope` (which surfaces the change really invalidated
   — a scoped review beats a full panel whenever the rest is unchanged), `--stop` (a BOUNDED condition; the recorder refuses
   "until no findings remain" and accepts "no new production-risk finding" or a named round count), and `--drivers` (the top
   cost drivers) — then cut the largest driver before spending on it.
   Buy ONE cheap Codex critique of the PROCESS itself — unnecessary serialization, duplicated verification, over-broad review
   scope, excessive stopping criteria, cheaper orders that keep the same guarantees — and record it with `--codex <file>`.
   It is a planning consultation, not a second loop. If Codex is down, record `--codex-unavailable "<why>"` and do the same
   analysis yourself; an outage never blocks the arc.
   A `review`, `write` or `mutant` launch at round 1 exits `RC_GATE` until this record exists, because the round-boundary
   profiler below cannot fire until a round has already been paid for — which is precisely the round this preflight prices.
   None of it buys speed with correctness, security, data integrity, deploy safety, or an explicitly required independent
   check: the target is equivalent safety with less serialization, less duplicated work, and less wall-clock.
