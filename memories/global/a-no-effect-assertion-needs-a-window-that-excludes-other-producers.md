---
name: a-no-effect-assertion-needs-a-window-that-excludes-other-producers
description: A "nothing happened" proof by counting side effects measures every producer inside its window, so narrow the window to the instant rather than advancing from wherever the clock sits
metadata:
  type: feedback
scope: global
---

When the only observable of a defect is a SIDE EFFECT COUNT — publishes, writes, sends, renders —
an assertion that the count did not move is a claim about the whole window you measured, not about
your subject. Every other legitimate producer inside that window is counted too, and the ambient
ones are invisible until the day one fires.

So size the window to the EVENT, not to the convenient endpoint. Step across the exact instant the
effect is due (snapshot, advance one tick past it, compare) instead of advancing from wherever the
clock happens to sit to somewhere comfortably beyond.

**Why:** a disposal test advanced a fake clock from mid-phase to past a drawn instant and asserted
the publish count was unchanged. It read 13 against an expected 12 — not because the thing under
test had leaked, but because a host-grace timer fell inside the advance. The subject was correct and
the probe could not say so. A two-millisecond window straddling the instant made the same probe
decisive for all four paths, because nothing else is scheduled for the one millisecond a drawn
instant lands on.

**How to apply:**
- Before writing the probe, enumerate every timer, retry, poll and watcher that could fire inside
  the span you were about to advance, and write that list next to the assertion as its bound.
- Prefer `advance(instant - 1 - now)` / snapshot / `advance(2)` over one long advance.
- Guard the probe against proving nothing: refuse an instant already in the past, and refuse a
  window that would cross the new phase's own deadline, reporting THAT rather than reddening as
  though the product had failed. Both guards fire during development, which is how you learn the
  probe was ambiguous.
- Where the effect genuinely cannot be isolated by a window, run the scenario twice — once with the
  subject armed, once without — and compare the DELTAS, so everything ambient is common to both.
- Treat a long advance in an existing no-effect test as a defect of the same class, whether or not
  it is currently green: it is green because no ambient producer has landed in it yet.

Related: [[a-control-must-match-the-probes-shape]] · [[absence-needs-a-probe-that-could-see-presence]] ·
[[a-surviving-mutant-may-mean-the-property-is-unobservable]] · [[pin-the-clock-in-clock-dependent-tests]]
