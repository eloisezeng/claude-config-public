---
name: a-pass-verdicts-summary-may-not-name-an-outcome-it-admits-alternatives-to
description: A gate's fixed PASS summary string asserting one branch of a verdict the gate deliberately admits two of is false on the other branch, and it contradicts its own per-item line
metadata:
  type: feedback
scope: global
---

A gate that prints per-item verdicts and then one summary sentence at PASS almost always writes that sentence as a FIXED STRING, naming the outcome its author pictured.
Where the gate deliberately admits alternatives for an item — "exercised, OR unobservable and that is not a defect" — the fixed sentence is simply FALSE on the other branch, and it contradicts the line printed two rows above it.
The contradiction is invisible until the alternative branch actually occurs, which is usually the FIRST real run, because the pictured outcome is the one the author had in mind while the unpictured one is what a freshly deployed system presents.

Measured 2026-11-24: a deploy gate's last line read `DONE — … the compressed writer is visible …` while its own per-read line, correct, read `the newest body-carrying row predates the deploy, so the compressed writer has not been exercised yet — unobservable, not a defect`.
Both printed in the same output, four lines apart, and the gate exited 0 either way.

**Why:** a summary is an AGGREGATE over the per-item verdicts, so it inherits `[[reconcile-aggregates-against-raw-rows]]` — but a hand-written string cannot disagree with the rows, because it never read them.
It is an unchecked claim sitting where a reader most trusts one, and a reader who takes the summary and stops has been told the opposite of the measurement.

**How to apply:** at every PASS summary, ask of each clause which per-item outcomes the gate ADMITS for it; a clause covering more than one may not name one of them.
Either derive the clause from the verdict the gate already computed, or name only what the pass establishes and defer the rest explicitly to the line that measured it ("read its own line above; the pass admits either, because …").
Then re-run the gate and read the summary against the detail lines, since the defect is only visible in one output together.
Where the gate carries its program inside a single-quoted shell block, the edit has its own trap — see `[[zsh-agent-shell-quoting-gotchas]]`: an apostrophe in the new comment terminates the block and reddens every test in the file at once.
