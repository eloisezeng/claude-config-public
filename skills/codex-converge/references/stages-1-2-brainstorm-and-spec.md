# Stages 1–2 — brainstorm, then the spec and its REACHABILITY GATE (from "The pipeline")

> Part of the `codex-converge` skill: `~/dotfiles/claude/skills/codex-converge/SKILL.md` says which stage reads this file.
> Every script path below (`$SKILL/run-codex.sh`, `loop.py`, `mutate.py`, `profile-loop.sh`, `review-output.schema.json`) is relative to the skill directory `~/dotfiles/claude/skills/codex-converge`, not to this `references/` folder.
> A section named in the text ("Keeping the loop short", "Who implements", "Encode constraints as guards", "the gate above/below", "the preflight above") is located by the section index in SKILL.md; "above" and "below" mean the order of that index.

1. **Brainstorm (Claude + Codex).**
   Run `superpowers:brainstorming` to explore intent and options.
   Ask Codex the same framing question independently (Terra at `medium`); fold its angles in.
   For an audit, the "brainstorm" is the discovery sweep: fan out Claude subagents per subsystem AND a Codex full-codebase pass, then consolidate + dedupe findings.
   When a design/UX decision needs the human, present a Lavish mockup (`visualize-in-browser` / `brainstorm-in-lavish` prefs), let the user pick, and fold the chosen option into the spec — this is the right place for the one human check-in in an otherwise hands-off run.

2. **Claude writes the spec — and answers the REACHABILITY GATE inside it.**
   A written design/spec doc (for a fix-set: the consolidated, deduped, severity-ranked findings + the intended fixes and any design decisions).
   Fold in every mockup/brainstorm critique so nothing is lost.

   Every spec answers these five questions in writing, each with a measured number and the query
   that produced it. A spec that does not is not ready to review, exactly as at the necessity gate
   in step 4.

   1. **For each value the change DECIDES on: which step fills it, and what share of live items
      carry it today.** A writer that exists is not a writer that runs. A 0% share is a finding —
      the check refuses everything — and a share far below what the design assumes is the same
      finding at lower volume. This share is also the fixture's contract in step 6: a test that
      hand-writes the unlocking value exercises the case production does not have.
   2. **Restart, retry, and half-landed-deploy behaviour.**
   3. **The largest real input**, read from the live system rather than imagined.
   4. **Every other page, email, report, digest or step that reads the same value** and must change
      with it. This is the question people skip, because its answer has no diff.
   5. **The LIVE values of every setting the change depends on** — not the code defaults, which
      describe a new deployment and not the running one.

   *Why this gate exists (measured, 2026-08-12→09-11):* across 178 merges to one repo, 72 repaired
   something already shipped. Of the 40 most recent, fully classified, the earliest point at which
   each was catchable was **live measurement for 14 and design review for 13 — and code review for
   0 of the 40**. No amount of additional reviewing of the diff reaches any of them, because every
   one is a fact about the running system that the diff does not contain. The five questions are one
   per measured class: value-production-rarely-writes 6, lifecycle/timing 8, production-scale 6,
   change-not-carried-to-every-reader 3, settings-default-vs-live 1. The origin case ran six review
   rounds without any round asking who fills the value its new check decided on; live, 0 of 271
   stored records carried it, so the check refused 100% of purchases.
