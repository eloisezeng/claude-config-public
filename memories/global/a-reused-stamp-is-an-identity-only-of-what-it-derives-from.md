---
name: a-reused-stamp-is-an-identity-only-of-what-it-derives-from
description: Keying "is this still the same X?" on an existing stamp of X's INPUTS is not an identity of X — derive the key from X itself and property-test both directions.
scope: global
metadata:
  type: feedback
---

When a decision asks "is this stored value still readable against the thing it was measured
against?", the key must be derived from THAT THING, not from the inputs that produced it — and
reusing the project's existing stamp is the tempting wrong answer, because reuse is normally the
right instinct and the stamp already exists for a neighbouring question.

An existing stamp is an identity of exactly what it hashes. It is therefore wrong in BOTH directions
for anything else: it can MATCH when the real artifact differs (a term the artifact depends on is
absent from the stamp) and DIFFER when the real artifact is identical (the stamp carries metadata
that need not change the artifact). Both halves are silent. The false match persists a wrong value;
the false mismatch discards work for a reason the user would not recognise.

The tell is in the stamp's own documentation. Read it before reusing it, because a stamp that
deliberately excludes something usually says so, and that exclusion is the bug.

**Why:** measured 2026-11-19 on the your-project repo. A saved label's block indices were judged by
`countStructureFingerprint`, the project's one era stamp, reused on a lane's own instruction. That
stamp excludes the practice window, which renumbers the blocks, so two different index grids shared
one stamp; and it includes `lyricSource`, a lyrics-timing flag and the section origins, none of
which has to move a block edge. Its own comment said the cause out loud: "that is why the drawn
layout itself is still not in here". It is the correct stamp for the neighbouring question — the
dancer's saved PLACE, which is keyed to the count structure — and the wrong one for a value keyed to
the blocks. Two independent review lenses each filed it at `high`.

**How to apply:** name the artifact the stored value is read against, then hash THAT artifact's own
content (the block edges, the column list, the schema's columns) with the project's one fingerprint
primitive. Derive the key inside the function rather than accepting it as a parameter, so no call
site can supply a mismatched one — that deletes the whole class rather than guarding it, per
[[encode-the-invariant-in-the-shape-not-another-guard]]. Then property-test both directions in the
same commit: equal artifacts give equal keys, and any single smallest change (one millisecond on one
edge) gives a different key. A one-directional test passes for a constant.

Related: [[a-gate-may-not-read-its-verdict-from-the-gated-party]],
[[verify-claims-against-artifacts]].
