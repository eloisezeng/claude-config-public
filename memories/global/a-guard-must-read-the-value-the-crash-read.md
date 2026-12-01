---
name: a-guard-must-read-the-value-the-crash-read
description: A crash on a DERIVED value gets its guard at that value's producer, and a finding's named field is a claim to re-measure, never the value to guard
metadata:
  type: feedback
scope: global
---

A finding that says "state X crashes site Y" names a FIELD, and the field it names is usually the
STORED one the reporter could see, while the crashing site reads a value DERIVED from it. A guard
keyed on the named field is then wrong in both directions at once: it refuses inputs whose derived
value is perfectly good, and it misses the inputs that actually produce the bad derived value.

So before writing any guard, run the finding's OWN fixture through the real producer and print what
the consumer would read. That single measurement either confirms the correspondence or refutes the
whole fix, and it costs one call. Then SWEEP every operand the producer takes — not only the field
the finding named — and report the conjunction that empties or breaks the derived value, because the
answer is routinely a conjunction of three conditions rather than the one condition named.

Put the guard at the PRODUCER of the derived value. That is where the invariant every consumer reads
by index belongs, it covers every consumer at once with no new layer, and it is usually INERT for
every input that already worked, so it needs no reachability argument to justify it — which matters,
because a bad-data finding's reachability is often undemonstrated. Look for the producer's own
documented promise first: a producer that already claims totality ("the never-empty guarantee") and
already synthesises a value on one degenerate path has a HOLE in a sibling path, and completing its
own stated promise is a smaller and safer change than a refusal layered above it.

Measured 2026-11-24 (your-project item 1): a committed fix refused every lesson whose stored `segments` was
empty, but the player never reads that field — its grid is `rephase(lesson)` derived from
`lesson.beats`. The finding's own fixture, 10 beats with `segments: []`, derives a 3-segment grid and
plays fine, so the refusal was a FALSE refusal, surfacing as two failures in an unrelated
practice-window spec whose fixture happened to declare `segments: []`. A 144-row sweep then showed
the derived grid empties only when the stored segments are empty AND no window is set AND no beat
survives the count offset. Thirty-three lines at the producer answered all of it, inert for every
working input, with the 58 call sites and the component's type untouched.

Two corollaries. A false refusal shows up in a test whose SUBJECT is something else, so read an
unrelated spec's new red as a claim about your guard's input before touching that spec —
code and require the inertness rows to stay green while the defect rows all fail, which is the split
that separates a repair from a behaviour change — [[absence-needs-a-probe-that-could-see-presence]].
