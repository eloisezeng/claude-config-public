---
name: a-retired-population-is-what-every-live-index-excludes
description: A retention/archive sweep's population is usually the exact set the schema's partial indexes exclude, and an unindexed child foreign key makes a parent delete cost a full child scan PER ROW even when that table is tiny
metadata:
  type: feedback
  scope: global
---

Before sizing any archive, retention or delete sweep, read the schema's INDEXES and its foreign keys, not
only its row counts. Two costs hide there and neither appears in a row count.

**The population you want to retire is routinely the one every index excludes.** A mature schema grows
partial indexes carrying `WHERE <row is still live>` precisely so the hot paths never pay for dead rows, and
the sweep's population is the complement of that predicate. So there is no index that can enumerate it, and a
`COUNT(*)` or an `ORDER BY` over it degenerates into a whole-table scan on exactly the table that is too big
to scan. Measured 2026-11-25: all seven `idx_dp_domains_live_*` indexes carried
`WHERE (status != 'passed' OR COALESCE(workflow_state,'') != 'CLOSED')`, and the 10,864,094 rows to retire
were the excluded side. The shape that works is a CURSOR over the primary key with the status filter applied
per batch, which is restartable, bounded, and never sorts. Two covering-index counts can still SIZE the
population without touching the table: count everything one side of the date index, count the live-index rows
on the same side, subtract (5,635 ms and 168 ms against 37 GiB).
Do not reduce the cursor to a single cutoff id either: anything that RESETS a row's timestamp while keeping
its id (a re-arrival, a reopen) breaks the monotonicity that a cutoff id assumes, so filter on the timestamp.

**An unindexed child foreign key is a per-ROW cost, so a tiny child table is not a safe one.** With
`foreign_keys = ON`, every parent DELETE runs an existence query against each referencing table, and with no
index on the child's FK column that is a full scan of the child. The trap is that the table being small reads
as harmless: sixteen child tables holding about 65k rows BETWEEN them still cost roughly 10 ms of scanning
per parent row, which is about 30 hours for 10.86M parents. Add the missing index — about 65k index entries,
free in storage — rather than switching `foreign_keys` off for the delete, because the index also makes the
child DELETE itself index-driven and keeps the integrity check doing its job. In a project that separates the
fresh-create DDL from the upgrade path, the column goes in BOTH, pinned by a test that drives the real boot
path.

**Why:** both costs are invisible in the measurement people actually take (how many rows, how many bytes),
and both turn a sweep that looks like an afternoon into one that cannot finish. See
[[measure-a-lanes-inlet-not-its-enable-flag]] for the sibling error of measuring the flag instead of the rows.
