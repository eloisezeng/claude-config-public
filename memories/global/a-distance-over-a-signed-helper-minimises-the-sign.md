---
name: a-distance-over-a-signed-helper-minimises-the-sign
description: "A cost or distance written over a helper that already returns a SIGNED, already-nearest offset minimises the sign rather than the magnitude, and the defect's answer can look BETTER than the correct one — read the helper's stated range before writing any arithmetic over it, and distrust a result that lands suspiciously close to the target"
metadata:
  node_type: memory
  type: feedback
  scope: global
---

Before writing any cost, distance, score or threshold over a helper's return value, read the helper's docstring for its RANGE and its SIGN, and write the arithmetic the range licenses — not the arithmetic the name suggests.
The dangerous pair is a function named like a *share* or an *offset* that is already signed and already measured against the NEAREST reference: `min(x, 1 - x)` is the right distance for an unsigned share in `[0, 1)` and returns a NEGATIVE number for every early sample when `x` is in `(-0.5, +0.5]`, so the minimiser chases the sign instead of the magnitude.

**Why:** measured 2026-11-26 in the your-project analyzer. A probe split a region of beats between two neighbouring steady runs at the cut minimising the summed distance from each beat to the nearest slot of the claiming run's beat, scoring each beat with `min(share, 1 - share)` over `beat_offset_share`, whose own docstring says the answer "lies in (-0.5, +0.5]".
Every printed cost was negative, which a distance in `[0, 0.5]` cannot be.
The defect's answer was the more attractive one: it put the disputed boundary at 61.35 s against the reference capture's 61.38 s, a 0.03 s match that read as a near-perfect result. The correct `abs(share)` cost put it at 63.99 s, 2.61 s away — still the right answer, and the one reported.

**How to apply:**
- A negative value from an expression that can only be a distance, a count, a share or a duration is the whole diagnosis. Print the cost, not only the argmin.
- Read a suspiciously GOOD fit as this class before reading it as success ([[surprising-result-check-metric-identity]]): the wrong metric is free to be flattering, and a near-exact agreement with the number you hoped for is the tell.
- Prefer the helper's own vocabulary to a re-derivation: where it already returns the nearest-reference offset, the distance is `abs(...)` and no second formula is needed.
- State the range you relied on in a comment beside the arithmetic, so the next variant of the cost is checked against it rather than against the name.
