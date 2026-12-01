---
name: read-the-loops-own-clock-before-blaming-the-work
description: A stage's own output cannot tell "this stage is slow" from "the host loop stopped" — read the artifact the LOOP writes on a schedule (a heartbeat) before instrumenting the work.
metadata:
  type: feedback
scope: global
---
When a periodic lane goes silent, read the clock the HOST LOOP writes on its own schedule — a
heartbeat row, a tick counter, a progress stamp — **before** instrumenting what the lane does. A
stage's own output is structurally unable to separate "this stage is slow" from "the process that
drives every stage stopped", because both produce exactly no rows.

**Why:** measured 2026-11-13 on the domain lane. A registry lookup lane produced ~920 answers in 65
seconds and then nothing for 38–436 seconds, over and over. Three expensive hypotheses were each
built and refuted in turn — a saturated libuv DNS thread pool (refuted by per-thread CPU), a
registry throttle (refuted by 15 paced requests answering in a 290 ms median with zero 429s), and
the stage's own selection query (refuted by timing it at 334 ms). One read of `heartbeat.beat_at`
then showed it **10.5 minutes stale** with no agent run of ANY kind started in that window and two
chain events unprocessed: the lane was not slow, the whole worker was wedged, and every instrument
pointed at the lane had been measuring the wrong subject. The heartbeat is written by the tick loop
itself, so a frozen heartbeat is direct evidence the loop is blocked rather than idle — and it is
one cheap read.

**How to apply:** at the first silence, read the loop's clock and ask "did ANYTHING run?" before
asking "why is this slow?". Then measure the silence as a DISTRIBUTION off that clock (every stretch
in which it fails to advance, with its duration) rather than from one anecdote. Check the run
boundaries too: a burst whose size equals exactly one run's time budget means the silence is the GAP
[[absence-needs-a-probe-that-could-see-presence]].
