---
name: a-briefs-cause-plus-wait-is-a-hypothesis-you-can-sit-inside
description: When an inherited brief hands you a CAUSE and a matching WAIT ("the machine is loaded, wait for load < 4"), try the blocked CAPABILITY directly before arming the wait — a wait derived from a wrong cause is indistinguishable from patience, reports upward as progress, and can never expire into a diagnosis
scope: global
metadata:
  type: feedback
---

A brief that names a cause usually also prescribes a WAIT, and the wait is the dangerous half.
A failing command returns an error you must read; an armed wait returns nothing at all, so a wait built on the wrong cause looks exactly like correct patience — to you, and to the user, who gets told "waiting for the load to settle" as if it were progress.
Worse, the wait's own condition can come true while the real fault is untouched, which then reads as readiness.

**Before arming any wait a brief prescribes, run the blocked CAPABILITY directly, once.**
Not the brief's proxy metric — the actual thing that failed.
This costs one command and it is the only step that can tell the two cases apart.

Measured 2026-11-23 on the your-web-app deploy.
The brief attributed 323 pre-deploy failures to CPU starvation (load average 22.37, Adobe Creative Cloud and `mediaanalysisd` eating four cores) and instructed: re-measure `sysctl -n vm.loadavg` and wait until the 1-minute figure is near 4.
I armed exactly that wait, control-tested the predicate in both directions, and reported it to the user — all before launching a single browser.
The load did fall, 22.37 to 9.92 to 5.10, entirely vindicating the proxy.
Launching the three engines directly took one command and settled it: **all three failed in 139-268 ms**, chromium naming `bootstrap_check_in ... unknown error code (141)`.
A CPU-starved launch does not die in 139 ms on a FATAL bootstrap check.
The real fault was the seat's Mach bootstrap namespace losing its per-user session services (`[[a-background-seat-can-lose-every-user-session-service]]`), and the prescribed wait could never have succeeded at any load.

**The tell is a MAGNITUDE mismatch between the proxy and the failure.**
Ask what the brief's cause predicts about *timing* or *shape*, then check that prediction, because the proxy itself will often be perfectly real and still irrelevant — the load was genuinely 22.37.
Two numbers describing one event that disagree by two orders of magnitude name a second fault (`[[surprising-result-check-metric-identity]]`).

**Correct the advice you already gave, in the words that change her action.**
Having relayed the brief's cause, I had told the user to toggle Wi-Fi, which acts on neither half of the real fault.
A retracted *diagnosis* is cheap; a retracted *instruction* she may already have acted on is not, so say plainly that the earlier action is not the fix and name the new one.
This is the one case where the ordinary rule — correct a number silently in place — does not apply, because she has an action pending on it (`[[a-setting-is-not-a-rate]]`).

Keep the brief's PROHIBITIONS while discarding its diagnosis.
A wrong cause does not license the fix the brief forbade: the gate here still ran the browser suite, and skipping an engine to buy green would verify less, which was exactly what the brief ruled out.
