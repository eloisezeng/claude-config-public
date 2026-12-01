---
name: a-duration-assertion-needs-two-settings-not-one-bound
description: "A lower bound on a configured duration passes for code that ignores the configuration — measure the same subject under TWO settings and assert the DIFFERENCE, plus one run on a clock the test owns"
metadata:
  type: feedback
scope: global
---

A test that configures a wait of 1,200 ms and then asserts `waitedMs >= 1200` and `elapsed >= 1200` is satisfied by code that ignored the setting entirely and took a 10-second default.
One bound in one direction cannot separate "obeyed the setting" from "waited longer than the setting", and the longer wait is the defect: the person sits there for the difference.

Two assertions together settle it, and neither is a measurement of the host.
**Run the same subject under two settings and assert the gap**: 400 ms and 1,200 ms, then `longer.waitedMs - shorter.waitedMs >= 600`.
A machine under load lengthens both arms alike, so the difference survives what any absolute bound cannot, and code that ignores the setting answers both arms in the same time and fails.
**Then take the clock away from the machine**: inject the clock AND the timers as one required field, advance to one millisecond before the limit and require no answer with the timer still armed, advance one more and require the answer with the reported wait equal to the setting.

Ship the limit's arithmetic as a pure function that takes the limit as a parameter and holds no default of its own, so there is nothing for a reader to fall back to and the sweep over starting instants, limits and elapsed times is cheap — `[[eval-clauses-are-code-not-prose]]`.

**Why:** measured 2026-11-28 in the your-extension-project extension. With the reader's deadline mutated to the 10-second default on a copy of the tree, the old R-009 browser test passed **in 10.7 s while the wait it configured was 1,200 ms**. After the change the differential test reported `10002` against its `< 1400` bound and the owned-clock test answered `waitedMs: 1200` at exactly 1,200, and both killed that mutant.
**The sharper case is where the WRONG source holds the SAME number.** A second limit on a different hop, a sibling package's constant, an inherited default: when its value equals your setting's committed default, a case built on that default hands over the same number whichever source the code read, so it cannot tell the two readers apart at all and the mutant "read it from the other constant" SURVIVES. Configure a value that is neither the default nor degenerate and assert that exact number, with the other source's figure written out as an explicit `notEqual`. The default is then a SECOND claim, not the same one: pin it in its own case and give that case its own mutant moving the default literal, because the first case is blind to it by construction. Measured 2026-11-29 in the your-extension-project plugin: `WIRE_TIMEOUT_MS` was `20_000` for a different hop and R-313's own setting defaulted to 20 seconds, so a configured 7 seconds was the only fixture in which the wrong implementation gave a different answer, and both mutants then died, each named by its own case.

Related: a bound in the other direction has the mirror defect — `[[wall-clock-ceilings-measure-the-machine]]`.
