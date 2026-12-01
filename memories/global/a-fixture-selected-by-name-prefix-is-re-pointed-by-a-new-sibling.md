---
name: a-fixture-selected-by-name-prefix-is-re-pointed-by-a-new-sibling
description: A test that picks its material by name PREFIX from a store the user writes into swaps its own subject the moment a sibling arrives that sorts earlier, so the red names the code and arrives days later; pin the whole identity and refuse a partial one before the lookup
scope: global
metadata:
  type: feedback
---

A test that resolves its material by "the first member whose name starts with X" has no subject of its own: it has whichever member of X's family currently sorts first.
Where that store is one the USER writes into — her saved recordings, her exports, a captures folder, a downloads directory — a new member arrives with no diff, no review and no notification, and if its name sorts earlier the test silently begins measuring different material.
The red then lands on whoever next runs the suite, days later, phrased entirely in the subject's own numbers, so it reads as a regression in the code under test.
Expect the family to have several members already: ask how many the prefix matches before believing it names one.

PIN THE WHOLE IDENTITY at every call site, and make a partial one IMPOSSIBLE rather than merely wrong — validate the name's shape and REFUSE anything shorter, with the length imported from whatever writes those names rather than re-spelled.
Put that refusal BEFORE the lookup.
Material of this kind is usually absent on CI, so the rows that consume it skip there; a refusal evaluated after the lookup is therefore invisible to CI and a regressed call site waits for the one machine that holds the material, which is the whole defect again.
A refusal evaluated first reddens on every machine, and a mutant reverting one call site proves it in both conditions.
Choosing WHICH member to pin is its own decision, and the corpus is the weaker answer to it.
A tracked fixture or required-corpus entry looks like the repo's answer to "which member is canonical", but several members are usually corpus-named, so that argument selects between candidates it cannot distinguish.
Pin the member the ROW'S OWN STATED NUMBER belongs to: the docstring, the header sentence or the spec line that says what this material measures is a claim about one member, and measuring every candidate shows which one it is true of.
Where the two arguments disagree, the stated number wins, because it is the thing the assertions were written from.

Resolve this by RE-POINTING, never by retuning: a literal that disagrees with freshly-chosen material is evidence about the choice, not about the number.
Measure each candidate member and print what the consumer reads from it — the measurement names the member the literals belong to, and usually shows every candidate is otherwise healthy, which is what rules out the code.

Measured 2026-11-26, your-project: `_saved_song_dir` in `test_music_end.py` took a video id and prefix-matched it.
Her machine held three recordings of the control song and six of another; one saved that afternoon, `Hyb31NC2F1E-302306fefa0a`, sorted ahead of the `Hyb31NC2F1E-c17625ebad81` every literal was measured against, because a digit sorts before a letter.
Per-recording replays read a last beat of 159.48 s and a last onset of 160.0087 s for the pinned one against 160.04 and 160.0319 for both others — exactly the file's two literals against one beat further on — and all three recordings were ACCEPTED, so no product behaviour had moved.
Three rows reddened at three different assertion sites on that one beat (159.48 against 160.04, a shortfall of 63.04 against 64), four days after the recording was saved.
The second subject cost a second commit: it was first pinned to the one recording with a tracked grid, and a peer lane had already argued the one whose last beat is the 129.98 s the file's own header states.
Replaying all seven read 233 beats and ACCEPTED for every one, five at a last beat of 129.98 and two at 129.96 — including the corpus-tracked one — so the verdict discriminated nothing and the stated number decided it.
Two independent lanes and a third branch all reached this same fix within a day, so before building one, grep the open lane ledger for the ARTIFACT: the peer lane held a measured hole and a better rule, and adopting both beat defending mine.
