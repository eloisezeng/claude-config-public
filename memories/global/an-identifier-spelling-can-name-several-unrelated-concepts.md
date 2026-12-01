---
name: an-identifier-spelling-can-name-several-unrelated-concepts
description: A rename's census must be taken by the value's PRODUCER, not by its spelling — one identifier name routinely belongs to several unrelated concepts in one tree, so even a word-boundary grep over-reports it many times over
metadata:
  type: feedback
scope: global
---

When a plan justifies a rename with "the rename IS the compiler census", the census it means is over
ONE concept. An identifier's spelling is not that concept. A generic name — `offsetSec`, `value`,
`startSec`, `index`, `mode` — is reached for independently by every author who needed that idea, so
one tree holds several unrelated things under it, and a sweep by the string renames all of them while
compiling, passing and reviewing as complete.

Take the census by naming the value's PRODUCER, then classify every hit against it. State the
discriminating rule in the handoff beside the count, because the count alone is the thing the next
seat will trust.

**Why:** the costly direction is silent. Renaming the three bystanders still typechecks — a rename is
consistent by construction — so nothing reddens, and the diff is now three unrelated refactors wearing
one commit's justification. The reverse error is just as expensive: quoting the string's count as the
work makes a six-site task look like a hundred-site one, and a seat sizing its window on that number
hands the task on rather than doing it.

**How to apply:** `git grep -nw '<name>'` first, because a bare `git grep '<name>'` also matches
`lyricsOffsetSec` and friends — then split the word-boundary hits by which function RETURNS or DECLARES
the value, and write the per-concept table, not the total. Keep separate counts for production and
test, since the test side needs the same split before any file is edited. Check whether the name also
crosses a WIRE: a serialised field keeps its name and its meaning even when the local feeding it is
renamed, so that site is a rename of the local, not a protocol change.

Measured 2026-11-23 on the your-project repo's Track B: `git grep 'offsetSec' -- web/` answered **102**
occurrences; `-w` cut it to 30 production in 7 files plus 76 test in 9. Those 30 were FOUR unrelated
concepts — the capture recorder's clock mapping, `GridCorrection`'s click-timing nudge, `currentLine`'s
lyric offset parameter, and `clipStart`'s audio-buffer offset. The rename owned **six** of them, in two
files, and the `offset_sec` form field they feed kept its name throughout.

Related: [[census-a-signature-change-by-the-symbol]] is the opposite failure, where a FIELD grep misses
rule a project guard already owns; [[git-grep-e-drops-word-boundaries]] for the `-w` mechanics;
[[a-findings-stated-radius-is-a-sample-not-a-census]] for the handed-forward count in general.
