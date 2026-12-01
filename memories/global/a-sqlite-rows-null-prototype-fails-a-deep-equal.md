---
name: a-sqlite-rows-null-prototype-fails-a-deep-equal
description: "node:sqlite returns each row with a NULL PROTOTYPE, so assert.deepEqual against an object literal fails while every column agrees, and the diff reads as a product defect; spread each row into a plain object, or compare two values that both came from the database"
metadata:
  node_type: memory
  scope: global
  type: reference
---

`node:sqlite`'s `.all()` and `.get()` return rows created with a null prototype. Node's
`assert.deepEqual` is prototype-sensitive, so comparing a row against an object literal FAILS even
when every column agrees, and the printed diff shows the two sides as identical except for a
`[Object: null prototype]` marker on the actual side. Read that marker as a claim about the
harness, not about the code under test.

Measured, 2026-11-30: `assert.deepEqual(rows, [{ replaces_version: 1, state: "running", ... }])`
failed with all four columns matching on both rows.

Two ways out, and the first is the one to reach for:

- Spread each row into a plain object: `.map((row) => ({ ...row }))`. Keep the reason in a comment
  beside it, because the next reader meets the same failure and will otherwise weaken the
  assertion to a column-by-column check.
- Or compare two values that BOTH came from the database, which is what an unchanged-row assertion
  already does: `assert.deepEqual(db.prepare("select * from install").all(), before)` passes,
  because both sides carry the null prototype.

A `.map((r) => r.column)` projection also sidesteps it, since the projected array holds primitives
— which is why some assertions in the same file pass while the full-row one fails.
