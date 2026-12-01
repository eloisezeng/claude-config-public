---
name: a-sentinel-accessor-carries-two-meanings
description: An accessor's null/zero/empty value usually carries TWO meanings — "it worked" and "we stopped waiting", "not started" and "the thing you are hunting" — and the one your feature exists for is the second; read the producer's own code for where it writes the sentinel before believing it, and prefer measuring the fact you need
scope: global
metadata:
  type: feedback
---

A feature that waits for something, or looks for something, usually reads a nearby accessor as its proxy.
**That accessor's sentinel value — `null`, `0`, `[]`, `false` — is written at more than one site in the producer, and the sites mean different things.**
The compiler cannot see it, every test passes, and the feature is dead in exactly the case it was written for, because the case it was written for is the one the second meaning covers.

Find it by reading the PRODUCER for every site that writes the sentinel, not by reading the consumer.
Then prefer measuring the fact you actually need over the proxy: the proxy's ambiguity is a property of someone else's bookkeeping, and the measurement is yours.

**Measured 2026-11-16, your-project, capture-stall-prevention review round 2.**
Two instances in one 6-commit range, each found by a review lens and each defeating the feature:

- A pre-roll waited for a rewind to land by polling `getSeekTarget() !== null`.
  `YouTubePlayerHandle` clears its pending target when a seek ARRIVES and equally when it EXPIRES unanswered after `SEEK_PENDING_MAX_MS` (2 s) — and 2 s sits inside the 5 s wait, so the expiry always came first.
  Every rewind the player never answered read as landed: the recorder started a second into the song with its leading audio missing, and the "could not get back to the start" message was unreachable.
  The fix reads the player's CLOCK against a threshold, which answers the real question (is it at the top of the song?) and is immune to the arrived/expired distinction rather than dependent on it.
  A threshold could decide it because the two positions are a factor of two apart by construction.
- The same recorder dropped every clock reading whose player time was not above 0, because "a player that has not begun reports 0".
  A player re-buffering at the TOP of the song also reports 0, and that is the hole the whole branch existed to measure: dropped, the next stored pair spanned the silence with a backward delta, which the stall rule reads as a rewind and skips, so the page measured no stall at all.
  The guard's original reason was real (such a reading would widen a DECISIONAL spread measurement), so the fix moved the filter to the two computations that need it and left the series whole for the one that does not.

The tell in both: the sentinel's two meanings differ in a direction that silently satisfies the consumer.
A fake that cannot express the second meaning hides it completely — the component fake had no way to say "the handle stopped waiting and did not move the clock" until a control named `expireSeek()` was added for it, which is why the defect survived a full review round and a green suite.
Pair with [[a-vendor-behaviour-your-design-relies-on-may-be-opt-in]] and [[absence-needs-a-probe-that-could-see-presence]].
