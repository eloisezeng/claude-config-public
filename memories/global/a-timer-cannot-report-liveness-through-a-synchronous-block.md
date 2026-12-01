---
name: a-timer-cannot-report-liveness-through-a-synchronous-block
description: a liveness/progress signal written by setInterval goes silent for exactly as long as synchronous work holds the event loop, so "it beats independently of the work" is false and the repair is a write at install, never a wider budget
metadata:
  type: feedback
scope: global
---

A liveness or progress signal emitted by `setInterval` (or any timer) reports NOTHING while synchronous work holds the event loop, because the callback is dispatched on that same loop.
So a module contract reading "the heartbeat fires on its own interval, independent of tick progress or duration" is true only for an ASYNCHRONOUS hang, and the sentence is the tell: it will have been written by someone thinking about an awaited call that never returns.
The same applies to a progress counter, a watchdog's own pulse, and anything whose job is to say "I am still here".

**Why:** two things follow, and the second is the expensive one.
First, the signal's FIRST emission is one whole interval late even on a healthy start, so anything comparing it against a start-of-process instant races it.
Second, a consumer that waits for the signal cannot distinguish "blocked" from "dead", so every budget it states is a guess about the block's length — and widening the budget is the repair that suggests itself and is always wrong, because the block is not bounded by anything the consumer knows.
Measured 2026-11-14 in `your-other-project`: a post-deploy check waited five heartbeat intervals (150 s) for the new worker's first beat, and ten of the twelve most recent worker boots held the event loop for over 170 s in one synchronous operation (181, 176, 178, 412, 176, 175, 206, 172, 71, 71, 174, 172 s), so the check reddened on every healthy deploy for a week. One green run in that streak was one of the two 71 s boots, which had the whole thing recorded as "a margin that is too thin" rather than as a broken mechanism.

**How to apply:** write the signal ONCE, synchronously, at install, before the work can start — then a consumer has something to read from the process's first instant and no budget has to cover the block.
Order it after anything that must read the PREDECESSOR's last value (a downtime-window capture, a previous-run reconciliation), because the install-time write overwrites it, and pin that order in a test; guard the write like every other boot callback, since a process must not fail to start because one liveness write could not land.
Expect the install-time write to break exactly one kind of test — a population guard counting the timer's firings over a window — and repair it by NAMING the install-time call in the sum (`1 + window/period`) rather than by bumping the number, measuring it before the clock moves.
Watch for the guard-in-front class while you do it: a `mockImplementationOnce` that armed a throw at call 1 was aiming at the timer's call and now aims at yours, so its own catch swallows the throw, logs a different message, and leaves the test green while asserting nothing — let the install write through and assert WHICH guard fired.
To find the block's size without guessing, look for an event-loop-delay instrument already in the tree (`monitorEventLoopDelay`); its histogram is usually cumulative, so a per-window `max` is that incarnation's single worst stall, and the SAMPLE COUNT corroborates it independently — a window that should sample ~20,000 times and sampled 9,445 was unavailable for most of it.
Fixing the signal is not fixing the block: say so, and file the block separately with its measurement — see [[enumerate-the-transforms-between-authoring-and-use]] for why the artifact that ACTS is not the one you reasoned about, and [[an-event-loop-bound-timeout-accuses-the-network]] for the sibling case where the blocked loop blames a dependency instead.
