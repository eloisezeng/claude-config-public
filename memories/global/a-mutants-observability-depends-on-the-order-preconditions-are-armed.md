---
name: a-mutants-observability-depends-on-the-order-preconditions-are-armed
description: Before calling a property unobservable, re-order the test's preconditions — a feature switched on BEFORE the triggering event leaves an in-flight effect whose own unconditional re-plan subsumes the branch under test, so the clean and mutated runs agree
scope: global
metadata:
  type: feedback
---

A mounted test establishes several preconditions before the action under test, and **the order it establishes them in decides whether the mutant can be seen at all**.
The trap is a precondition that, once armed, leaves an effect IN FLIGHT.
Downstream code almost always re-plans unconditionally when something is already in flight — that is the correct design, because a torn-down effect has to be re-planned — and that unconditional branch sits in front of the conditional branch the mutant lives in.
The clean run and the mutated run then take the same path and agree, which reads exactly like `[[a-surviving-mutant-may-mean-the-property-is-unobservable]]`.

So when a mutant survives a mounted test, vary the ORDER before concluding the property has no observable effect.
Arm the precondition AFTER the triggering event, so nothing is pending when the branch under test runs.
Then say in a comment that the ordering is load-bearing and why, because the next person to tidy the test will move it back.

Measured once, three attempts at the same defect (a restore that falsely claimed a segment re-entry, so a rolling player spoke a count-in into nothing):

| the test's shape | clean | mutant |
|---|---|---|
| head parked on a segment entry | 1 count-in | 1 count-in |
| head mid-segment, count-in enabled BEFORE the window replacement | 1 count-in | 1 count-in |
| head mid-segment, count-in enabled AFTER it | **0** | **1**, at a position that is no segment's entry |

The first two readings would have been written up as "no outcome test can see this", and the fix would have shipped pinned by nothing.
The masking branch was `countInRunning`, a flag the handler captures before its own await precisely so an interrupted run-up is re-planned.
Reading that flag's purpose is what named the ordering to try.

The cheap instrument is a script that runs the SAME test clean and mutated and prints one line each, rather than a judgement after one run: arm in place, restore in a `finally`, and prove the file byte-identical by sha256 afterwards — `[[never-arm-a-fault-in-an-auto-syncing-tree]]`.
Printing the mock's CALL ARGUMENTS rather than its call count is what turns "something fired" into "this exact run-up fired at this exact time", and that is the line that distinguishes the two causes.
