---
name: sqlite-may-drive-a-join-from-a-low-selectivity-index
description: SQLite can pick an index on a low-selectivity column over the primary key and drive a join from the huge side; unary + on that column suppresses it, measured 103 s to 0 ms
metadata:
  type: reference
scope: global
---

Joining a small set against a huge table on its PRIMARY KEY does not guarantee SQLite uses that key.
If the `WHERE` clause also tests a **low-selectivity indexed column**, the planner may drive from
THAT index instead and walk the huge side.

Measured 2026-11-25 against a 14.6M-row table:

```sql
-- SEARCH d USING INDEX idx_status (status=?)   -> 97,865 / 82,791 / 103,427 ms
SELECT COUNT(*) FROM (SELECT DISTINCT domain_id FROM small) x
  JOIN big d ON d.id = x.domain_id WHERE d.status = 'passed' AND d.created_at < ?;

-- SEARCH d USING INTEGER PRIMARY KEY (rowid=?) -> 0 / 0 / 0 ms
SELECT COUNT(*) FROM (SELECT DISTINCT domain_id FROM small) x
  WHERE EXISTS (SELECT 1 FROM big d
                WHERE d.id = x.domain_id AND +d.status = 'passed' AND d.created_at < ?);
```

Two changes, and the second is the one that matters: a correlated `EXISTS` keyed on the primary key,
and **unary `+` on the low-selectivity column**, which is SQLite's documented way to make a term
unusable by any index without changing its value or truth.

So never accept "it joins on the primary key" as a performance argument — **read
`EXPLAIN QUERY PLAN` and require the string `INTEGER PRIMARY KEY`**, not merely "an index". A
specification or acceptance criterion that says "uses an index" is satisfied by the 103-second plan.
Related: [[scale-test-large-data-paths]] · [[a-uniform-key-fixture-cannot-measure-a-missing-index]]
