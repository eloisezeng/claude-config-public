---
name: two-refusals-sharing-one-constant-are-total-by-construction
description: A finding about one guard read in isolation recommends narrowing the constant it shares with the guard upstream, which is what opens the gap it fears — sweep the operand and assert totality
scope: global
metadata:
  type: feedback
---

Two refusals that SHARE one constant can be complementary BY CONSTRUCTION, and a review reasoning about one of them in isolation will recommend giving it a tolerance "of its own" — which is exactly what opens the gap it fears.

A correctness lens filed a high finding at 0.99 confidence saying a 10% tempo step was rewritten as a lost beat, and recommended a tempo-step discriminator narrower than the broad steady-interval tolerance the term reused.
It had read the predicate alone and never driven the case through the caller, which its OWN recommendation asked for.

Reproducing it first settled it: no step size is rewritten at any length.
At or below the shared 1.15 tolerance the stepped section's intervals are still within tolerance of the GRID's median, so the upstream run-finder keeps the section INSIDE the steady run and no carry ever reaches it; above 1.15 the section leaves the run and the tempo term refuses it.
Sharing the constant is what makes the pair total, so moving the two thresholds apart is the defect.
This is the inverse of `[[two-rules-refusing-one-input-need-a-separating-band]]`: there the two rules needed a band between them, here they need the SAME number.

**How to apply:** reproduce through the CALLER before acting on any finding about a predicate, then sweep the operand the finding names (twelve ratios from 0% to 150% here) and assert the TOTALITY — in one refusal or the other, never neither — rather than patching the cited line.
The sweep is the assertion that reddens if either constant moves alone, which no test of the cited function can be.
Record in the docblock that the sharing is load-bearing, at the site a future reader would "fix", because the next reviewer will file the same finding.

**Why:** a lens reasons over the code it was pointed at, so a guard upstream of its subject is invisible to it, and the recommendation it writes is locally sensible and globally wrong.
See also `[[a-new-first-guard-retires-the-old-ones-coverage]]` for the same blindness in the other direction.
