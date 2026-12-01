---
name: a-specs-corpus-is-one-store-not-every-consumer
description: A spec's "measured over the whole corpus, nothing else moves" names ONE store of fixtures, while the change's consumers live in several — derive the consumer set from the suite's own imports of the function you are changing, never from the corpus the spec counted
scope: global
metadata:
  type: feedback
---

A converged spec that says "measured over all sixteen folders: five move and eleven do not, and no other verdict changes" reads as a census of the change's blast radius. It is a census of ONE STORE. The pipeline it changes is consumed by every fixture store in the suite, and the spec's author counted the store the arc was about.

The costly shape is that the plan's own designated regression surface is drawn from the SAME vocabulary as the spec's corpus, so it is green too, and the reds land in files neither document names. The arc then looks finished and verified.

Measured 2026-11-26, wiring one pipeline term into `analyzer/app/audio.py`. The spec's corpus table over 16 saved songs matched the implementation row for row, and the plan's named regression surface (two files, 88 tests) read 88 passed / exit 0 — identical to its baseline. The full suite read **8 failed**. Five were the designed gate. **Three were recordings in other stores entirely**: one capture whose grid is pinned by exact beat times, the SAME capture seen again through a `±3` count manifest (one finding with two reporters, not two findings), and a music-end fixture whose eight-count reading moved from 1.9890 to 1.999999999999998. Nothing in the spec or the plan mentioned any of the three.

**The check is one grep and it costs nothing: list every test file that reaches the function you are changing, then subtract the spec's corpus by name and read what is left.** Those are the fixtures nobody predicted for, and they are where the undisposed findings will be.

Then treat each as a finding about the CHANGE, not as an expected value to retune: read the test's own claim first, rule per fixture whether the change improved or degraded it, and fix the expectation only where the ruling says the change is right. A number that got CLEANER under the change (exactly 2 where it read 1.9890) is a hypothesis about the change being correct, not evidence of it. Fix the spec's corpus paragraph in the same change, so it says which population it counted.

