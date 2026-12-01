---
name: a-quality-check-cannot-see-that-its-input-was-damaged
description: A check that refuses a derived artifact cannot tell "the subject is bad" from "the copy I was handed is bad" — so it must measure its input's own integrity, name THAT in the refusal, and log the numbers, because the input is usually not kept
scope: global
metadata:
  type: feedback
---

A quality check reads a COPY of its subject: a recording of a song, a scrape of a page, an export of a table, a screenshot of a screen.
When the copy is damaged in transit, every number the check computes is honest about the copy and wrong about the subject — and the check has no way to know which it is looking at, so it refuses the SUBJECT with confidence and sends the user to fix the wrong thing.

The damage is invisible downstream because the damaged copy is **self-consistent**.
Measured 2026-11-15 in `your-project`: a dancer recorded her browser tab playing a song, and the analyzer answered that 27 places in the song had a missing beat and that she should tap 156 beats by hand.
The song passes all six checks on clean audio.
Her recording had lost packets, and `ffmpeg` concatenates decoded samples ACROSS a container gap rather than filling it, so an 82.33 s timeline decoded to 76.73 s with every beat after the first hole early — a shorter file that is internally perfect and matches nothing real.
No check downstream of the decode could have seen it.

**Why:** the refusal's content was a measurement of the capture presented as a fact about the song, and its advice (tap 156 beats by hand) was expensive, unnecessary, and aimed at the one thing that was not broken.

**How to apply:**
- Measure the copy's own integrity BEFORE the work, from the copy's own metadata rather than from the decoded result — the decode is what hides the damage. For a container, that is the packet timestamps; for a scrape, the response status and length; for an export, the row count against the source's.
- Make that read a **diagnostic that can answer "unmeasured"** and never "healthy": a broken integrity read may not refuse work that would otherwise have succeeded, and may not report zero damage either. Absent means unmeasured, never 0.
- Give the refusal a **verdict per cause**, chosen by a pure function over the measurements, and name the measurement in the sentence the user reads ("lost audio in 28 places, 5.6 s in all") so the advice points at the thing that is actually broken. Two causes that both fired need a stated precedence, and that precedence gets its own test, because no rendered sentence can show an ordering.
- **Log every refusal's numbers**, each check's measurement beside its limit plus the integrity read, because the copy is usually discarded (here for copyright) and the log line is then the only artifact the next diagnosis has.
- Repair the copy where repairing is honest — filling a gap with silence keeps the timeline true — and keep the control that a clean copy decodes **unchanged**, since that is the path every healthy user takes.
- A damaged copy whose checks PASS after repair is accepted: the integrity read decides which refusal to explain, never whether to refuse.

Related: [[an-event-loop-bound-timeout-accuses-the-network]], [[a-new-detectors-first-run-measures-the-detector]], [[verify-claims-against-artifacts]], [[a-test-fixture-may-not-invent-a-payloads-field-names]], [[dry-run-bounds-writes-not-resources]].
