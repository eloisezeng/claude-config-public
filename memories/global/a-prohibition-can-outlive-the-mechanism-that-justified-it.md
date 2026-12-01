---
name: a-prohibition-can-outlive-the-mechanism-that-justified-it
description: A rule like "never hand-edit a prompt" is reasonable only where a generator exists — carried onto a stage that has none, it forbids the only way to do the work, so when an inherited command turns out unrunnable, ask which stage its prohibition was written for before repairing the tool
metadata:
  type: feedback
scope: global
---

A workflow that spans stages accumulates prohibitions, and a handoff copies them forward as one
list. Each was written against a MECHANISM — "never hand-edit a prompt" presupposes a generator
that produces prompts — and the mechanism is usually stage-specific while the prohibition is
phrased universally. On the stage where the mechanism does not exist, obeying the rule forbids the
only available route, and the block reads as a missing tool rather than as a mis-scoped rule.

Measured 2026-11-23: four consecutive seats carried forward
`make-prompts.py --round N --stage impl --base B --head H --lenses=...` beside the instruction
"Never hand-edit a prompt". The command had never been run. The script takes
`--stage {spec,plan}`, REQUIRES a `--doc PATH`, and is a document reviewer end to end — its shared
header opens "You are ONE lens of a three-lens review panel on a DESIGN DOCUMENT, **not on a code
diff**", and every lens body is hard-coded questions about that document. There was no `impl` stage
to fix a flag into; an implementation stage meant authoring three new lens bodies.

**The repair was not in the tool.** The same arc's sibling track had already run two implementation
rounds, with hand-authored facts blocks of 600-700 lines each (scope and what is NOT in scope; the
user's decisions QUOTED rather than paraphrased; what the range changed and why; then the lens's own
question), beside a saved diff and a per-lens verdict. For that stage the authored facts block IS
the artifact, and "never hand-edit a prompt" belonged to the stage that has a generator.

**How to apply.** Run every inherited command the turn you inherit it, which is the general rule
([[a-declared-gate-command-may-never-have-been-run]]). When one proves unrunnable, do not reach
first for either the override or the tool: ask which stage each prohibition beside it was written
for, and look for a SIBLING that already did this stage — a precedent in the tree beats a repair you
invent. Then write down which stage the prohibition governs, so the next seat does not re-derive it.

**Why it stays hidden.** Both halves read as settled ground truth, and they are individually true.
A command in a handoff is never executed by its author, and a prohibition has no stage field, so
nothing in the artifact can disagree with itself. The contradiction surfaces only when somebody
types the command.

Related: [[a-codebase-may-have-rejected-your-fix-in-writing]] · [[an-inherited-environment-fact-is-a-stale-measurement]].
