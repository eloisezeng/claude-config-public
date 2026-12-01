---
name: a-run-record-column-that-only-ever-holds-one-value
description: A column recording "was this work counted?" on rows only written by work that ran holds one value forever; the free half is the rows nobody wrote
metadata:
  type: feedback
scope: global
---

When a table's rows are written ONLY by work that ran, a column recording the counting
verdict for that row is constant by construction: the rule answers `counted` for every row
the table can ever gain, so the column pins nothing and a test asserting it passes for a
broken counter.
The complement — the work a stored result answered for free — has no row and therefore no
column to live in, which is exactly why the column looks like it carries the distinction
and does not.

**Why:** the free half of a run is defined by ABSENCE (an item whose row already existed and
was left alone), so any per-row field describing it is describing the wrong population.
A reader that wants "what did this run cost" is asking about two sets, one of which is the
rows carrying the run's own id and the other of which is the rows carrying somebody else's.

**How to apply:** stamp each row with the id of the run that MINTED it, index that column,
and let the run report itself by reading those rows back — the counted half is the rows it
wrote, the free half is the items it skipped. Call the counting rule per item all the same,
so no second copy of it is written, and derive the returned numbers from the read-back rather
than from the loop, so a write the database refused cannot be reported as done.
Measured on your-extension-project's `annotation_label`: a `counted` column would have held 1 in every row
[[a-guard-must-be-satisfiable-not-just-failable]]
