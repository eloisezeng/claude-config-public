---
name: two-arms-with-the-same-series-indict-the-instrument
description: Two independent arms of an A/B measurement producing the SAME per-sample series prove the instrument is not reading its subject, so compare the arms to each other before tuning any threshold
metadata:
  type: feedback
scope: global
---

When an A/B measurement has a treatment arm and a control arm, compare the two arms' RAW per-sample series to each other BEFORE touching the detector's threshold.
Two independent runs of anything that genuinely varies — a video, a load, a clock, a network — cannot produce the same values in the same order.
When they do, the instrument is not reading its subject at all, and every negative it has reported is vacuous rather than informative.

This is the cheapest positive control that exists for a measurement, because it needs no second fixture, no forced-on state and no browser run: the data you already have answers it.
It also survives the failure mode that threshold tuning cannot, since a detector whose capture is blind reads the same at every threshold, and a smarter rule over the same bytes inherits the blindness.
Replacing an absolute threshold with a per-arm STEP detector is a real improvement and still answers nothing here — ask which SUBJECT the samples are about before asking which rule to apply to them.

Measured 2026-11-21, a caption-flash probe: `lit_frames` was 0 in both arms under an absolute threshold of ~2,090 bright pixels while the strip's own bright frames lit ~700, and the step detector built to replace it then found a step of exactly 0.0 at the moment of interest in BOTH arms.
Run-length encoding the two arms showed the identical sequence (1407, 697x~30, 695, 696, 704, 1219, 1235, 1266, 1273, 1280, 1281, …) from two separate browser launches, and a steady 1,280 of 70,560 pixels is 1.8% of the strip — the shape of a thin static element, not of video.
The capture did not contain the video's pixels, so the blindness was in the CAPTURE and one cause explained both detectors' zeros.

The repair order follows from that: prove the capture contains the subject using a property the feature under test does not control (park the subject in two states that differ for an unrelated reason and require the two captures to differ), and only then ask it about the feature.
A timing number read off the PAGE's own clock survives all of this — it was never the detector's output — so say plainly which of your numbers the blind instrument produced and which it did not.
Related: [[a-new-detectors-first-run-measures-the-detector]] · [[absence-needs-a-probe-that-could-see-presence]] · [[a-control-must-match-the-probes-shape]] · [[a-layer-with-the-same-effect-may-not-establish-the-property]]
