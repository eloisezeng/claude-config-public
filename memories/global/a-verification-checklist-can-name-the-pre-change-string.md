---
name: a-verification-checklist-can-name-the-pre-change-string
description: An inherited "confirm X is present" list is worded BEFORE the change it verifies, so a zero hit can mean the change landed rather than that it was lost — read each item against what the round was told to DO, and expect a removed string's surviving hits to be a live sibling mechanism sharing its vocabulary rather than the residue the brief warned about
scope: global
metadata:
  type: feedback
---

A handed-forward verification checklist is written by the session that did the work, in the words that session had in front of it at the time.
Two of its items are therefore unreliable in opposite directions, and both failures read as a defect in the published artifact rather than in the list.

The first is a string the change RENUMBERED or RENAMED.
The checklist names the pre-change spelling, so a correct round returns ZERO hits for it, which reads exactly like the change having been lost.
Resolve it by asking what the round was told to DO, then grepping for the POST-change spelling and requiring the same count.

The second is a string the change REMOVED.
A brief that has met this class usually warns that the surviving hits will be the file's own HTML comments recording what was removed and why.
The costlier case is different: the surviving hits are a LIVE SIBLING mechanism that shares the removed thing's vocabulary, so nothing in the hit's text says it is innocent, and a count alone cannot separate it from residue.
Open every hit and name the mechanism each one belongs to.

Measured 2026-11-28, republishing round 6 of the your-project practice mockup as version 9.
The inherited list said to confirm "the four `See screen 10.` links inside the your-extension-project pop-ups".
The served copy returned 0 for `See screen 10.` and 4 for `See screen 9.`, because the round's own task one had deleted a screen and renumbered Genius from 10 to 9: the zero WAS the pass.
In the same pass the list said to confirm `id="sharing"` was absent, which it was at 0 occurrences, while the bare word `sharing` still returned four hits — none of them a comment, and all four live code: two building the single-Label share control on the Label's own bar, and two in screen 7's own Share screen, which the deletion was explicitly not allowed to touch.

The general rule is that a checklist item is a PREDICTION about an artifact that did not exist when it was written, exactly as a pre-drafted report's source clauses are — see [[a-setting-is-not-a-rate]] — and the cheap way to settle one is the round's own stated intent, not the brief's vocabulary.
Related: [[an-inherited-prediction-names-a-population-count-it]], [[an-inherited-environment-fact-is-a-stale-measurement]], [[a-verification-probe-must-read-the-key-the-writer-wrote]].
