---
name: a-flag-a-rule-ignores-must-carry-its-diverging-value-in-the-state-table
description: Where a rule reads a flag only after an early return, a mutant that reads that flag directly diverges ONLY in the early-return states, so the state table must give those states the flag value that makes the divergence visible — the value a reader would naturally set to false because the rule ignores it.
metadata:
  type: feedback
scope: global
---

When a decision function returns early and reads a flag only on the paths past those returns, the
mutant that replaces the rule's answer with a direct read of that flag agrees with the rule on
every path that reaches the flag. It can only diverge where the early return fired. Those are
exactly the states a state table is most likely to give the flag's *inert* value, because the rule
ignores it there and an inert value reads as the honest minimum.

Set the flag to its DIVERGING value in every early-return row, and say in the table why. The
mutant then fails in precisely those rows and nowhere else, which is an attribution to named cases
rather than to a count.

**Why:** the state the rule alone gets right is the state the rule decided WITHOUT reading the
flag. A table that zeroes the flag there makes the rule and the flag agree everywhere, and the
mutant survives against a complete-looking suite.

**How to apply:** for each early return in the rule, list the flags the function reads only after
it; for each such flag, set it in that row to the value that would change the drawn output if the
flag were read; predict which rows must fail before arming; then require the failing set to EQUAL
that prediction. A wider failing set means the mutant also broke something else and the
attribution is not clean; a narrower one means a row still carries the inert value.

**Measured (your-extension-project G2-4, 2026-11-29):** `openedTemplateView(why, installed, everShared, own)` returns
early for `!installed` and for `why === "straight after install"`, and reads `everShared` only
afterwards. The mutant taking the "more info" block from `everShared` directly agreed with the rule
in seven of nine states. Giving the `after-install` row an `everShared` of **true** — against the
instinct to set it false, since R-383 drops the block there regardless — made it diverge, and the
armed mutant came back **2 failed / 16 passed**, failing exactly `not-installed` and
`after-install`, the two early returns.

Related: [[a-mutants-killer-is-decided-by-which-input-difference-the-assertion-rests-on]] is the
diagnosis side of the same fact, for a mutant that has already survived; this is the table-design
side, applied before arming. [[plan-assertions-need-reachable-alternatives]] is the same demand one
level up: an assertion is worth only the alternatives its fixture makes reachable.
