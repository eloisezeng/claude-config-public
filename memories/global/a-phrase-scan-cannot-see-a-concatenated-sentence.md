---
name: a-phrase-scan-cannot-see-a-concatenated-sentence
description: A guard that greps source files for a RENDERED string is blind to any sentence assembled from `+`-joined fragments — it passes by tautology and its own positive control cannot find it, so make the asserted string one contiguous literal.
metadata:
  type: feedback
scope: global
---

A source-copy guard — "no surface may spell this phrase for itself" — works by reading each
candidate file and asking whether it CONTAINS the function's rendered output.
That predicate can only ever find text that exists contiguously on disk.
So a sentence built as `'first half '  + 'second half'` is absent from EVERY file, its own owner
included: the scan reports zero offenders for it however broken the predicate is, and the
positive control that lifts the owner's exclusion cannot find it either, so nothing proves the
guard can fail for that phrase at all.

Measured 2026-11-17 in `your-other-project`: three new autonomy-label sentences were first written
wrapped across lines for readability, which left `gateDescription.sources.test.ts` passing on all
three by tautology while a hand-typed copy in `Agents.tsx` would still have been caught (a copy is
typed as ONE literal, which is the asymmetry that hides the hole).
Rewriting them as single contiguous literals in a frozen `Record` — long lines in a file whose
others cap at 103 chars, stated in a comment as the reason — made the control real: it then
demanded each phrase be found in exactly the owner, and the same control killed an armed mutant
that restored the old literal to the component.

**How to apply:** when a guard asserts a STRING's uniqueness or absence, ask where that string
exists contiguously before trusting the result; make the owner hold it as one literal, and add a
per-phrase control demanding the scan find it in exactly the owning file.
A phrase that genuinely must interpolate (a value spliced into it) cannot be covered this way at
all — say so beside the assertion and guard the DERIVATION instead (assert the owner reads the
constant), rather than leaving a row that proves nothing.
This is the string-level case of [[a-guard-must-be-satisfiable-not-just-failable]], and the same
blindness as [[a-mention-is-not-a-property]] seen from the other side: there the guard accepts a
mention for a property, here it cannot see the property's own text.
