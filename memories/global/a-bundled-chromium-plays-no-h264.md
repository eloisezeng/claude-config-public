---
name: a-bundled-chromium-plays-no-h264
description: Playwright's bundled Chromium ships without the proprietary codecs, so an MP4 fixture loads and never plays and the first browser check reads as a product defect
metadata:
  type: reference
scope: global
---

Playwright's bundled Chromium is the open-source build, so it carries VP8, VP9, AV1, Opus and Vorbis
and **not** H.264 or AAC. An MP4 fixture therefore reaches `readyState 1` — it has metadata, a
duration, a width — and then never decodes a frame, so `play()` resolves, `currentTime` does not
advance, and the first assertion to fail is one about the subject under test. The failure is read as
a defect in the code, because nothing in it names the codec.

Generate a video fixture as **VP9 in WebM** and measure the play before committing it, in the same
browser the suite uses, rather than trusting the file:

    ffmpeg -f lavfi -i 'testsrc=d=30:s=320x180:r=30' -an -c:v libvpx-vp9 -b:v 120k out.webm
    # then, in the bundled Chromium: duration, readyState, and that currentTime ADVANCES under play()

`readyState` alone is the trap, since the MP4 reaches 1 and sometimes 4. The advance is the check.

Measured 2026-11-28: the same `testsrc` at 30 s and 320x180 came to 123,518 bytes as H.264/MP4 and
284,226 bytes as VP9/WebM, and only the WebM advanced. Where the fixture must also be silent, `-an`
plus `ffprobe -v error -select_streams a -show_entries stream=index` returning nothing proves there is
no audio TRACK, which is stronger than `muted` on the element: a later change cannot un-mute a track
that does not exist. See [[a-verification-can-play-sound-into-her-room]].
