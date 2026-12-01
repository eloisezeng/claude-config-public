---
name: an-index-finding-names-a-shape-assert-the-engines-plan
description: a review finding that names a column list names a SHAPE, and a shape can be exactly right while the behaviour is gone — a PARTIAL index on the same leading column satisfies every structural check and the engine then refuses to use it, so assert the engine's own query plan for the REAL statement, imported from the module that runs it, with a control statement the index cannot serve
metadata:
  type: feedback
scope: global
---

"Add an index on `(account_id, created_at DESC, id ASC)`" is a finding about a SHAPE, and the natural test is a shape test: read `sqlite_master`, compare the column list, go green.

That test passes for an index the engine will not use.
A PARTIAL index — the same name, the same leading column, a `WHERE` clause the real statement does not match — satisfies every structural check written that way, and the planner silently goes back to a full scan.
The behaviour the index exists for is simply gone, with nothing red anywhere.

So assert the PLAN, not the shape: run the engine's own `EXPLAIN QUERY PLAN` against the statement the product runs, IMPORTED from the module that runs it rather than retyped, and require the rows the index buys.

Column DIRECTIONS are load-bearing and are the second thing only the plan can see.
An engine can walk an index backwards to satisfy a reversed `ORDER BY`, but only when every column reverses TOGETHER.
`created_at DESC, id ASC` is mixed, so measured against SQLite 3.54.0: `(account_id)` alone, `(account_id, created_at, id)` all-ascending and `(account_id, created_at DESC, id DESC)` all-descending each leave a sort behind, and only the exact mixed spelling removes it.
An index on the WHERE column alone is the attractive wrong answer, because it makes the `SEARCH … USING INDEX` line appear while `USE TEMP B-TREE FOR ORDER BY` stays.

Take a CONTROL in the same run, or the absent sort line proves nothing: a statement the index CANNOT serve must print the sort.
Measured 2026-11-29 against production D1, the real list statement reported `SEARCH share USING INDEX share_account_id (account_id=?)` and no sort row at all, while the same statement with `ORDER BY tab` printed `USE TEMP B-TREE FOR ORDER BY` beside it.

Two facts worth carrying.
A `REFERENCES` clause creates NO index on the child's column — it indexes the parent's key — so a foreign key is never an answer to "is this column indexed?".
An index is invisible to the previous deploy's code: it changes which plan the engine picks and nothing about what any statement means, which is why `CREATE INDEX` is safe to apply BEFORE the upload in an expand-migrate-contract order.

Related: [[schema-index-survives-table-rebuild]], [[a-uniform-key-fixture-cannot-measure-a-missing-index]], [[a-mention-is-not-a-property]], [[absence-needs-a-probe-that-could-see-presence]].
