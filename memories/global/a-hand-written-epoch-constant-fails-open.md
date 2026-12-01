---
name: a-hand-written-epoch-constant-fails-open
description: A hand-computed absolute-instant literal (an epoch, a deadline, a cutoff) is unreadable at every magnitude and fails OPEN when wrong, so round-trip it to a date string beside the constant and make the predicate's FIRST evaluation the control
metadata:
  type: feedback
  scope: global
---

A ten-digit epoch looks exactly as plausible when it is a year out as when it is right, so nothing in the ordinary review path can see the error: the typecheck accepts it, a reviewer reads it as "the number for that date", and the comment next to it is a CLAIM about the literal rather than a check on it.
Measured 2026-11-18: I wrote `GATE=1763454600 # 2026-11-18T08:30:00Z` into a clock gate meant to defer eleven hours of polling, and that epoch is **2025**-11-18T08:30:00Z.

**The failure direction is what makes this a class rather than a typo: a wrong instant usually fails OPEN.**
A gate whose deadline has already passed does not refuse — it admits everything immediately, so the deferral it existed to provide silently does not happen and the expensive branch runs at once.
Here the first evaluation went straight to the box instead of answering locally, which would have been eleven hours of unnecessary SSH polling reading as a working hold.
The same asymmetry holds for a cutoff that is too early, a lease that has already expired, and an "ignore anything before T" filter whose T predates the data: each one opens rather than closes.

**The repair is two things, and the second is the one that actually caught it.**
First, do not write the instant as a literal at all where the script can derive it from a human-readable date; where a literal is unavoidable, print its round-trip (`datetime.fromtimestamp(x, timezone.utc).isoformat()`, `date -u -r x`) in the same breath as the constant, so the artifact states the date rather than asserting it in a comment.
Second, and decisively: run the predicate ONCE before arming any wait on it and read what it actually did.
My gate was caught by a single evaluation whose log line read `rc=1 NOT-SENT` — it had reached the network — where the correct line reads `before the 08:30Z gate (20165s to go), no box call`.
Reasoning about the literal would never have found it; executing it and reading which branch it took found it in one call.

**Generalize to any constant whose units make every wrong value look like a right one**: epochs, durations where milliseconds and seconds are both four-to-seven digits, byte counts against character counts, a cohort day against a processing day.
For each, the artifact must print the value in the unit a human reads, next to the value the code uses — see [[measure-what-reaches-context-not-disk]] on slicing and measuring in the same unit, and [[pin-the-clock-in-clock-dependent-tests]] on why a guard may not read the wall clock either.
A control that forces the opposite answer is the general form: [[absence-needs-a-probe-that-could-see-presence]].
