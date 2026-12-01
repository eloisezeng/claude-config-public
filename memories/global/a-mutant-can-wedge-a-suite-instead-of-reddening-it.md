---
name: a-mutant-can-wedge-a-suite-instead-of-reddening-it
description: A mutant does not only make a suite go red, it can make one HANG, and a hang is indistinguishable from patience — bound every suite at a MULTIPLE of its own duration in the same run's positive control rather than a wall-clock literal, kill the child as a process GROUP because subprocess.run's own timeout kills the direct child and orphans the worker that is actually stuck, and report the wedge under its own name because a wait with no deadline is as likely to be the test's defect as the code's
scope: global
metadata:
  type: feedback
---

A mutation battery's two expected outcomes are "a test refused this" and "nothing noticed".
There is a third, and it is the worst: the mutant makes a suite **never finish**.
Measured 2026-11-29 in your-extension-project, the first battery run ever to get past its positive control sat on mutant 16 of 105 for a full hour, with the process alive and not one further line of output.
Nothing in the run said anything was wrong, because a stalled run and a slow run print the same thing: nothing.

**Bound every suite, and derive the bound from the run's own calibration.**
A wall-clock literal measures the machine (see `[[wall-clock-ceilings-measure-the-machine]]`).
The positive control already runs every suite once on an unmutated copy, so each suite's duration there IS the calibration: budget `max(floor, margin × that suite's own control time)`.
Fifteen times, with a sixty-second floor for the suites the control finishes in a tenth of a second, worked.
A slower machine then gets a proportionally longer budget instead of a red nobody caused.

**Kill the process GROUP, not the child.**
`subprocess.run(..., timeout=)` kills only the direct child.
A test runner that spawns per-file workers leaves the worker that is actually stuck orphaned and still holding its port, and that is precisely how the hour above was spent.
Use `Popen(..., start_new_session=True)` and `os.killpg(os.getpgid(pid), SIGKILL)` on the timeout, then confirm no suite process survives the run.

**Count a wedge as a kill, and name it anyway.**
The suite did not pass, so the mutant obligation is met and the run should not refuse for it.
But "a test refused this mutant" and "this mutant stopped the suite finishing" are two different facts, and the second one names a wait with no deadline, which is as likely to be the test's defect as the code's — so print it under its own label and list the wedges again at the end.
File the test-side fix as its own piece of work: the one wedge above was a single test waiting on an event the mutant prevented.
