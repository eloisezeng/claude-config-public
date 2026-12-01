---
name: a-guards-mutation-anchor-is-source-text-your-change-can-delete
description: A guard proving its own rule can refuse splices a mutant at a literal source string, so a change that rewrites that line silently disarms all of its controls
scope: global
metadata:
  type: feedback
---

A guard that proves it CAN REFUSE — the positive control every boolean check owes
(`[[absence-needs-a-probe-that-could-see-presence]]`) — usually arms its mutants by splicing text at a
LITERAL ANCHOR STRING copied from the subject's source. That anchor is incidental syntax, not the
property, so any change that rewrites the anchored line disarms every control at once while the
guard's real assertion still reads green.

Expect this whenever you change the SHAPE of a statement rather than its meaning: turning a single
`await` into a batch, hoisting a value, renaming a local. Measured: `const written = await` vanished
from `worker/signin.js` when the mint became a `batch([...])`, and all three mutants in
`agents/check_no_meta_acceptance.mjs` stopped landing — 6 assertions failed at once, in a guard about
a rule the change never touched.

**Re-point the anchor at the DECLARATION rather than the expression that fills it**, which survives a
rewrite of the right-hand side, and pin it as EXACTLY ONE occurrence: an anchor matching twice mutates
a position the guard did not choose, which is a silent change of subject instead of a loud failure.
A guard whose "the mutant really changed the copy" assertion fails is working correctly and is telling
you its anchor moved — fix the anchor, never the assertion. The same class covers any mutation harness
keyed on source text, including `mutate.py` recipes carried between rounds
(`[[a-mutants-anchor-may-cover-one-clause-of-a-multi-clause-predicate]]`,
`[[a-mutant-must-arm-where-the-consumer-reads]]`).

**An anchor spanning TWO STATEMENTS also anchors their ADJACENCY**, so the explanation of the change that rewrote them may not sit between them: a comment inserted there un-arms the mutant exactly as deleting the line would. Put the note in the function's doc comment and say there that the two statements below are load-bearing as adjacent lines. Before committing any change, re-run the mutants of every EARLIER task whose files you touched and not only your own, since a repaired anchor is proved only by a kill, and read WHICH assertion each kill names: a case of yours that runs first reports the kill while an older case's assertion goes unmeasured. Settle that by building an isolated copy (`git archive $(git write-tree)`), removing your newer test file, and arming there. Measured 2026-11-29: two landed mutants anchored on one function's two adjacent statements, both repaired and re-proved, and all three of that task's mutants were being reported as killed by the newer task's cases.

Arming a mutant by ADDING A COLUMN is the sibling trap: the new placeholder changes the statement's
arity, so every bind site must move in the same copy or the mutant dies on
`takes N parameter(s) and N-1 were bound` — a MISARMED run that reads as a kill and proves nothing.
