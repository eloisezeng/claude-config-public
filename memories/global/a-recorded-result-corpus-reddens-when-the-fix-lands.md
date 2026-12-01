---
name: a-recorded-result-corpus-reddens-when-the-fix-lands
description: A corpus test asserting each item still reaches its RECORDED result reddens on the improvement you were asked for, so read such a red as the acceptance criterion arriving before reading it as a regression
metadata:
  type: feedback
scope: global
---

A test of the form "every saved item still reaches its accepted result" is a CHANGE DETECTOR over an
approved artifact, not a correctness test.
The moment a deliberate fix makes one item better, that test goes red and says so in the vocabulary
of a regression: a status that MOVED.
So read the diff in its message before reading the red as a defect — `failed → passed` on the very
check the task was written to fix is the acceptance criterion arriving, and the work left is to
update the recorded expectation to the new truth, not to undo the fix.

**Count the reds as facts, not as tests.**
Two red tests are routinely ONE fact, and the cheapest way to find out is to run the second one
alone: a test that shells out to a command (a merge gate's advertised command, a CLI, a sibling
suite) fails on that command's exit status, so it inherits every red the command has and reports it
in its own words at its own subject.
Measured 2026-11-23: a tail-rule fix left `1940 passed, 2 failed`, and the second failure —
"the command the merge gate prints exited 1 where the gate runs" — was the first failure seen through
a subprocess. Attributing them separately would have bought a diagnosis of the merge gate.

**The corollary that costs the most.** Such a corpus cannot distinguish "better" from "worse"; it
only knows "different". So when you update the recorded result, assert the NEW numbers by name and
keep the ones that must NOT move beside them — in the measured case the song's coverage check now
passes while its eight-count check still refuses it at 1.9890 against a 1.35 limit, and the brief had
PREDICTED exactly that split. An update that records only the improvement throws away the half of
the expectation that was doing the work.

[[verify-claims-against-artifacts]].
