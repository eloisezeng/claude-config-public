---
name: a-load-time-migration-can-move-a-row-into-a-deleted-population
description: A refusal measured on the STORED record reads false while a load-time migration rewrites the very field the refusal reads, so the row is kept before the transform and destroyed after it.
metadata:
  type: feedback
scope: global
---

When a refusal is measured on a stored record and reads FALSE, that answers for the record as
STORED, and the record a load-time transform hands the refusal is a different one.

Boot paths stack transforms in one mount: a migration re-keys, a back-fill fills, a sanitizer
strips, and only then does the keep-or-delete rule run. Measuring the rule on what is on disk is
measuring the wrong value, and the direction of the error is the costly one — a row the
measurement calls safe is destroyed, and the probe that cleared it is a correct measurement of a
value nothing in production reads.

The sharpest case is where the transform SUPPLIES a conjunct the refusal needs, because then
the transform and the deletion look unrelated to anyone reading either one. Measured, in the your-project
repo, over the same legacy lesson:

| the plan as the predicate sees it | playable id | too old to keep? |
| --- | --- | --- |
| as stored, `videoUrl: /media/<id>.mp4` | `null` | **false — kept** |
| after the migration re-keys it to `youtube:<id>` | `<id>` | **true — DELETED** |

The refusal's third conjunct was "this lesson can be re-analysed", which only a fetchable video
id satisfies. The migration's whole job was to supply that id. So the row was safe for exactly as
long as it was unaddressable, and the predecessor's probe — run over every predicate against the
seeded plan — correctly read false on all of them and recorded the cause as UNKNOWN.

**How to measure it instead.** Name every writer that runs between the read and the rule, in boot
order, and evaluate the rule on the value AFTER each one, not on the stored value. One table with a
row per stage is the whole diagnosis, and the control is the stage-by-stage disagreement itself:
false before, true after, with the one field that moved named. Confirm it in the live consumer too
(here, a browser probe showed the key absent after the load and the app silently adopting its
bundled default in the lesson's place), because a predicate table is still a claim about predicates.

This is one instance of [[enumerate-the-transforms-between-authoring-and-use]] measured at the
point of USE rather than at authorship: the record that is JUDGED is not the record you stored.
Related: [[act-on-fresh-state-anchor-by-identity]] — fresh is not informed, and re-reading the row
does not help when the transform runs after the read.
