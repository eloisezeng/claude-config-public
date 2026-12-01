---
name: an-intermittent-failure-is-a-rate-not-an-environment
description: Turn a single intermittent failure into a measured rate on your own machine before attributing it to CI, using a budget far below the failure's scale and a walk that samples every ordered transition equally
metadata:
  type: feedback
  scope: global
---

One failure on CI and one pass locally is not evidence about CI. It is one sample per side of
something whose rate nobody has measured. **Measure the rate before naming a cause**, locally,
by repeating the one action the failure is about hundreds of times.

Three design choices make that cheap and make the answer sharp:

1. **Set the per-attempt budget far below the failure's scale, not near it.** A normal attempt took
   23-55 ms and a stuck one was still stuck at 90 s, so a 5 s budget separates them with a 100x
   margin and costs 5 s per catch instead of 90. A budget near the normal latency measures the
   machine (`[[wall-clock-ceilings-measure-the-machine]]`); a budget near the failure's scale makes
   the experiment unaffordable and is why the rate goes unmeasured.
2. **Walk the state graph so every ORDERED transition is sampled equally** — an Eulerian circuit
   over the states, which exists whenever each state's in-degree equals its out-degree. Cycling
   A→B→C→A confounds "into C" with "out of B"; the circuit separates them in one run. Measured: a
   confounded walk said "the C transition", and the circuit said "INTO C from either neighbour,
   never into A or B" — 34 of 1,206 against 0 of 2,412.
3. **Instrument the fork that decides WHERE the fault is, not just that it failed.** For anything
   client/server, record whether the response ARRIVED and how big it was. A complete answer in 1-3
   ms with the page still unchanged puts the fault in the client, after the data is in hand, and
   kills every "it is slow on CI" theory and every timeout fix at once.

What this bought (2026-11-12, your-other-project): a red `e2e (chromium layout)` filed as a CI-only
flake of one spec at one viewport was a **2.8% product defect reproducible on this machine** —
clicking one sub-tab failed to switch the view 34 times in 1,206 clicks while its two siblings
failed 0 in 2,412 — found in about 12 minutes of measuring. CI was not special; it merely sampled
the defect twice per run. The two CI samples disagreed about the viewport, which was the tell that
the viewport was noise.

Two corollaries worth keeping:

- **A stall is not slowness, and no budget fixes it.** Establish which you have by scale: 40 ms
  normal against >90 s stuck is a stall. Only then is "widen the wait" even the wrong answer to the
  right question.
- **A mitigation that moves the rate is not a fix.** Disabling the link prefetch took it from
  20/402 to 4/402. Revert it and say so, rather than shipping a 5x reduction as a cure
  (`[[verification-claims-are-earned-per-item]]`).

The instrument is a copy of the failing test with the one action timed and counted, deleted
afterwards; the measured rate and its control go in the commit message and in the test's own
comment, so nobody restores the flake believing it was coverage
in a required check as a coin flip.
