---
name: a-precondition-read-in-a-second-round-trip-races-the-repair
description: A test that breaks something and then reads the breakage over a SECOND round trip races the repair it exists to prove, and the red lands on the precondition, accusing the break instead of the healing
metadata:
  type: feedback
scope: global
---

A test for self-healing behaviour has three steps: break the thing, assert it is broken, assert it
healed.
The middle step is a precondition guard, and it is the one that flakes, because the repair under
test is usually FAST -- an animation frame, a microtask, an observer callback -- while the test's
reading of the breakage is a round trip to another process.

Under load the repair wins, the precondition reads the healed state, and the test goes red naming
the BREAK ("the panel is off the page at this point") rather than anything about healing.
That red accuses the step that did its job, so the next reader debugs the wrong half.
Measured: identical bytes passed twice and failed once; the break and its reading were two
`page.evaluate` calls, and the rebuild was a rAF, which beats a CDP round trip whenever the
machine is busy.

Fix it at the mechanism, not with a longer wait: put the break and the reading of it in ONE
synchronous turn of the subject's own execution context, so no scheduler can interleave.
An observer or frame callback runs after the current task, so a count read in the same synchronous
body as the mutation is deterministic -- the race becomes impossible rather than less likely,
which is the difference between a cure and a rate shift.

Then sweep the class instead of the instance: list every site that mutates the subject, and check
whether each reads its consequence inside the same turn.
A sibling that mutates and then calls the product's own settle path synchronously is not a member,
so the sweep's answer is usually a small number, and that number is worth writing down.
