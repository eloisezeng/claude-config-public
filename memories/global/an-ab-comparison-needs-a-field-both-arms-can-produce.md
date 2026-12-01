---
name: an-ab-comparison-needs-a-field-both-arms-can-produce
description: An A/B whose compared field is empty by design in BOTH arms reads as a clearance while proving nothing about that field.
metadata:
  type: feedback
scope: global
---

Before running a differential A/B, ask what the compared field's value would be in EACH arm if the
suspected defect were real — and confirm the producing code path can emit a non-empty value at all.
A field that is empty by construction in both arms makes "identical" vacuous, and the vacuous
result is indistinguishable from a genuine clearance, so it is reported as one.

**Why:** a handoff sent me to settle a reported section regression by posting one file to two
analyzers and diffing "section labels AND their start/end times". The two agreed exactly, which
cleared the merge — but `sections` was `[]` in both arms because a commit six days earlier had
made the route assign an empty tuple unconditionally (`REQUEST_LESSON_SECTIONS = ()`, "approved
design point 7: request-produced lessons show count blocks only"). That commit was an ancestor of
BOTH arms, so the section comparison could not have differed however broken the code was. The
clearance was still correct, but only because the OTHER compared fields — beats, segments,
barStartBeats, countPhrases — were ones the route really produces (430, 52, 112 elements), and
those carried the whole verdict. The field named in the objective carried none of it.

**How to apply:** for each field the experiment compares, name the line that WRITES it and check
it is reachable with a non-empty value; where it is not, say so and move the verdict onto the
fields that are, rather than letting an empty-equals-empty row stand in the diff table. Pair it
with a positive control on a sibling input that SHOULD populate the field — mine returned 31
lyric lines and still zero sections, which is what exposed the design-point discard rather than
any merge. See [[absence-needs-a-probe-that-could-see-presence]] and
[[a-guard-must-be-satisfiable-not-just-failable]]: this is the same defect one level up, in the
EXPERIMENT rather than in a guard.
