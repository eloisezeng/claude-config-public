---
name: scoping-a-transform-does-not-narrow-its-population
description: scoping a repair to one path to protect a population makes the guarantee "by construction" — then census the NEW path's population, because the CONDITION you key on is not exclusive to the CAUSE you are fixing and a lookalike member gets transformed too
metadata:
  type: feedback
scope: global
---

A repair keyed on an observable condition gets scoped to one code path so it cannot reach the population it would damage.
That scoping is worth doing and it is genuinely "by construction" — a caller census proves the other path is unreachable, which is stronger than any tolerance.
It also answers only half the question, and the half it answers is the one you were already worried about.

The condition you key on is EVIDENCE of the cause you are fixing, never identical to it.
Some other cause presents the same way in the only signal the code has, and a member of the new path's population sits there looking exactly like the case you built the repair for.
So census the NEW path's population too, member by member, and measure what the transform does to each — not only to the member that motivated it.

Measured 2026-11-18, a your-project app's beat analyzer.
Chromium's voice processing was damaging tab captures of music, and the fix was to request it off.
A second repair lifted a QUIET capture's level, because the player's volume reaches the capture (volume 0.30 gave capture RMS ratio 0.3009) and the beat model loses beats as level falls (157 beats at +2 dB, 148 and refused at -3 dB).
Peak normalization on both decode paths was rejected because one of three approved-by-ear reference songs decodes to peak 0.2968, so lifting it is +10.5 dB and moves a grid a person had approved.
Scoping the lift to the CAPTURE decode path fixed that: a caller census showed `extract_audio_window` is reached only by the capture route, so the approved grids — which run through `extract_audio` — are identity by construction.

Then the capture population itself was measured, which is the step that nearly did not happen.
Three of the four passing captures decode to peak 1.0000 and the lift is exactly a no-op on them, grid identical to 0 ms.
The fourth is a capture of the QUIET-MASTERED song, at peak 0.2895 — it passes at that level, and the lift fires on it with a gain of 3.420, moving its grid from 426 beats to 428.
A quiet player and a quiet master are indistinguishable in the decoded signal, which is the only evidence the analyzer has, so the lift cannot tell them apart and never will.

Ship it with the consequence NAMED rather than discovered later, assert the post-transform verdicts for any member the transform touches, and prove the no-op direction exactly — a full-scale member's output must be byte-identical with the transform in place, which is the assertion that would catch the rule drifting into an attenuation.
The degenerate rows are what fix the function's shape: a target below the member's own value computes a gain of 0.928, and a "lift" that can attenuate is not a lift, so the pure function returns 1.0 there and the case table has a row for it.

Related: [[a-deliberately-exempt-member-breaks-every-population-guard]] · [[counting-a-set-is-not-classifying-it]] · [[an-inherited-environment-fact-is-a-stale-measurement]] · [[a-gate-may-not-read-its-verdict-from-the-gated-party]]
