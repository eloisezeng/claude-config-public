---
name: a-dead-code-deletions-green-suite-measures-nothing
description: A green suite after deleting an unused symbol is guaranteed by the symbol being unused and therefore proves nothing — the same green would greet deleting the WORKING code beside it, so the measurement owed is a mutant on the enclosing function's real behaviour, which is where a dead-record deletion routinely discovers the function was never covered at all
scope: global
metadata:
  type: feedback
---

Deleting an unused symbol is the one change whose green suite is guaranteed in advance.
Nothing read the symbol, so nothing can observe its removal, and the suite would be equally green if the deletion had been of the **working** code beside it.
Reading that green as evidence is circular: the premise of the task is what makes the result certain.

**The measurement actually owed is about the enclosing function, not the symbol.**
The symbol has no behaviour to mutate — that is precisely why its deletion is safe and precisely why the green proves nothing.
So arm a mutant on what the function really decides, point the suite at the mutated copy, and read whether anything fails.

Measured 2026-11-29 in `your-university_scheduler`, deleting four write-only lines from `applyCohortDeltas`, the function that applies a student's matriculation-year deltas to the Institute's core graduation requirements:

- The deletion's own green was 155 checks, all exited 0 — certain in advance, as above.
- With every `patch` delta made **inert** on a copy of the tree, four checks that read cohort state (`test_breakdown`, `test_year_picker`, `test_panel_audience`, `test_registrar_audit`) **all exited 0**. A cohort's core requirements could have stopped applying entirely with the suite green.
- The control came first, because "the mutant did not change the answer" is byte-identical to "the checks never read the mutated copy": with `applyCohortDeltas` made to **throw**, all four exited 1. The survival was therefore a fact about the suite.

So the deletion shipped with its repair in the same commit: a 38-assertion shape test deriving its expectations from the catalog data file, and an 8-mutant battery whose last mutant is at the **call site**, since every mutant inside a function leaves "does the caller still ASK it?" untested — `[[a-mutant-must-arm-where-the-consumer-reads]]`.

The general form: whenever a change's green is implied by the change's own premise, name the property the region is *supposed* to have and measure THAT.
A deletion is the clearest case, and the family includes any no-op refactor, any rename, and any "this is already true" fix — `[[a-rule-that-is-already-true-by-construction-hides-its-defect-upstream]]`.
