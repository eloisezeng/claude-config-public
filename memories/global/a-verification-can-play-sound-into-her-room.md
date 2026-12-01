---
name: a-verification-can-play-sound-into-her-room
description: a check that plays audio, speaks, or takes the camera acts on the user's ROOM, not only on the repo — announce it before the first run and never launch one unattended
metadata:
  type: feedback
scope: global
---

A verification can reach OUT of the machine. A live tab-audio capture plays the song through her
SPEAKERS for its full real-time length, a text-to-speech check talks, a camera check lights the
webcam. Every one of those acts on the room she is sitting in, and an unattended session cannot
see that she is in a meeting.

**Measured 2026-11-18.** An inherited ship checklist named a live `REAL_CAPTURE=1` walkthrough as
step 2 of nine. I launched it twice without a word about what it does; each run played a song out
loud. The user interrupted the job twice — "lets not test this right now", then "or don't test
something with sound - i'm in a meeting right now". The second message carries the whole rule: the
first instruction sounded like a preference about testing, and it was about her ROOM.

**Why:** every other check in that repository is silent — headless Chromium with fake media
devices, a decoder reading files — so "run the suite" carries no warning, and the one check that is
audible looks identical in a checklist. The handoff file that named it said nothing either, because
the predecessor had run it while she was at the keyboard.

**How to apply:**
- Before the FIRST run of any check that plays audio, speaks, or opens the camera or microphone,
  say so in one line and name how long it lasts. A real-time song capture is minutes of audio, not
  a beep.
- In an unattended or background session, do NOT launch one. Finish every silent part of the
  objective, file what the audible check would have answered, and say plainly that it is pending
  her go-ahead. A merge gate is not blocked by it where the check is gated out of CI.
- Split what the check proves. The song-independent half is usually measurable in SILENCE: a
  real browser's reported capture settings came back from a muted `getDisplayMedia` probe, which
  settled the actual question (all three processing flags verify off) with no playback at all.
- When she stops it, stop everything noisy and PROVE the room is quiet — sweep `ps` for the
  browser and the runner, do not assume the test's own teardown ran.
- A handoff that names an audible step must label it, so the next session does not learn this the
  way I did. Mark it in the checklist itself: the reader obeys the list, not the paragraph above it.

Related: [[notify-on-response]] · [[report-background-progress-with-eta]]
