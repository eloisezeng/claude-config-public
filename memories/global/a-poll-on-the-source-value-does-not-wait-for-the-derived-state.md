---
name: a-poll-on-the-source-value-does-not-wait-for-the-derived-state
description: Polling the value you just assigned is satisfied instantly and never waits for the state the consumer actually renders from, so a read taken straight after measures the previous instant
metadata:
  type: feedback
  scope: global
---

A wait on the value you WROTE is not a wait on the value the subject READS.
Assigning a source (`video.currentTime`, a store field, a query param, a file) moves it synchronously, while the consumer usually renders from a DERIVED state refreshed by an event, a subscription, a tick or a re-render — so a poll on the source clears on the assignment itself, and the read taken straight afterwards measures the PREVIOUS instant.

**Why:** the failure does not look like a race.
It looks like a stuck value, because two different inputs produce the same stale output and the number is perfectly plausible for one of them.
Measured 2026-11-23: an e2e spec seeked a `<video>` to two instants inside one band, guarded each seek with `expect.poll` on `v.currentTime`, and read the SAME painted fill, `0.500`, at both — the strip renders a React state that the player sets from the video's `timeupdate` event, so the first seek had propagated and the second had not.
The poll was never a wait at all.

**How to apply:** wait on the CONSUMER's own published state, which is the production code's completion predicate — the attribute it stamps, the fill it paints, the row it writes — never on the source and never on a bigger constant.
Name the event or subscription that carries the value across the seam before writing the wait; one grep for the setter usually names it.
Where the derived state only refreshes while something is RUNNING (a playing clock, an open stream, a live poller), start that rather than nudging the source, because a paused source emits nothing to propagate.
Related: [[relaxing-a-wait-removes-what-it-silently-provided]], [[never-wait-on-an-event-the-subject-can-prevent]], [[a-new-detectors-first-run-measures-the-detector]].
