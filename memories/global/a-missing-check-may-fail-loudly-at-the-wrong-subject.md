---
name: a-missing-check-may-fail-loudly-at-the-wrong-subject
description: an inherited "this would pass silently" is a guess about WHICH WAY the gap fails — measure it, because a check that fails loudly while blaming the wrong party is the expensive case and the assertion you add has to earn its place against that, not against a false green
metadata:
  type: feedback
scope: global
---

A brief that says "without this assertion the whole change is a fail-open" has named a GAP and
guessed at its SHAPE. The two shapes cost different things and call for different fixes: a gap that
passes green is invisible, while a gap that goes red at the WRONG SUBJECT sends the next reader to
debug a party that did nothing — and that reader is usually a person being told they made a
mistake.

**Measured 2026-11-18.** A live tab-capture walkthrough was about to be muted with Chrome's
`--mute-audio`, and the risk was that the recording went quiet with the speakers. The inherited
charge said a silent capture "must FAIL loudly, never pass as success". I built the silent capture
and ran it through the production path before writing the assertion. It did not pass: every
container-level check called it HEALTHY (`lost_audio_sec=0.0, lost_places=0, timeline_sec=30.001`),
the decode gave peak 0.0, the level lift correctly returned a gain of exactly 1.0, and the beat
detector then REFUSED it — with "fewer than two beats were detected … Tap at least 8 beats to build
a grid." So the real hazard was never a false green. It was a red, arriving after a whole song had
played, that blamed the DANCER'S TAPPING for a mute the harness had applied.

**Why it changes the fix and not just the write-up.** Knowing the failure is a misattribution moved
the assertion EARLIER — to the moment the recording is posted, before the analysis — so the run
fails in seconds with the cause in the sentence, and it made each cause its own verdict
(`unmeasured` · `empty` · `silent` · `faint` · `healthy`) rather than one boolean. Had I written the
assertion against the guessed shape, it would have sat at the end beside a check that already
fired, and the misleading sentence would have survived underneath it.

**How to apply:**
- Build the bad input and run it. One silent file through the real path answered this in a single
  command, and no amount of reading could have.
- Ask which SUBJECT the existing failure accuses. A refusal phrased in the user's vocabulary
  ("record it again", "tap at least 8 beats") is a refusal that will be read as being about the
  user.
- Place the new assertion where the cause is still knowable, which is upstream of the check that
  currently fires, and give each cause its own named verdict with a tested precedence.
- Correct the inherited premise in the artifact the next session reads, in the same change. The
  brief's sentence stays wrong otherwise, and it reads like a measurement.

Related: [[a-quality-check-cannot-see-that-its-input-was-damaged]] ·
[[an-inherited-environment-fact-is-a-stale-measurement]] · [[verify-claims-against-artifacts]]
