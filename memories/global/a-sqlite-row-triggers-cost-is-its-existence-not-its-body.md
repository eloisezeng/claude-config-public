---
name: a-sqlite-row-triggers-cost-is-its-existence-not-its-body
description: A SQLite row trigger costs what it costs because it EXISTS on the table — SQLite drops the one-pass UPDATE optimisation and redoes full index maintenance — so the cost scales with the table's index count, is paid per STATEMENT EXECUTION, and the remedy is in the caller, never a cheaper trigger
metadata:
  type: reference
  scope: global
---

Measured 2026-11-25 on a 30-index table, 20,000 rows per arm, three alternating A/B pairs, medians: an `UPDATE … WHERE id = ?` cost **1265.2 ms** with three row triggers installed and **165.5 ms** without them, a ratio of 7.65.

The decisive control is a trigger whose `WHEN` is literally `0`, so its body can NEVER run: it still costs **1205.2 ms**.
The cost is therefore the trigger's EXISTENCE on the table, not its body, not its target and not its condition.
SQLite drops the one-pass `UPDATE` optimisation whenever any row trigger exists on a table, so it must fetch the whole old row and redo complete index maintenance — which is why the cost scales with the INDEX COUNT rather than with anything about the trigger.

Three consequences that each refute an obvious remedy:

- **A "cheaper" trigger does not exist.** Moving the write to a sibling table cost MORE (1280.1 ms), because the trigger still lives on the hot table. Making the `WHEN` go false by stamping in the same statement still cost 7.92x.
- **It is per STATEMENT EXECUTION, not per row.** Batch 1 → 7.93x, batch 10 → **0.94x**, batch 100 → 1.05x. So the remedy is to BATCH THE CALLER. Census the callers before assuming one exists: all 165 writers of the relevant columns were `WHERE id = ?` executed per row, so there was no bulk writer to re-aim at and the 8x was multiplied by the caller's own loop.
- **`AFTER UPDATE OF <columns>` is load-bearing and must be pinned.** A statement writing NEITHER named column cost 55.4 ms with the column list and 561.7 ms as a bare `AFTER UPDATE`, about 10.7x. That column list is what keeps an unrelated multi-million-row back-fill at 21.5 ms against 22.0 ms with no triggers at all. Pin it with a test and a mutant; a comment is not a pin.

**A separate, permanent correctness trap in the same place:** never write a trigger's `WHEN` as a negated equality over a nullable column.
`NOT (a = 'x' AND b = 'y')` is NULL when either column is NULL, so the trigger does not fire, and SQLite's "not true" becomes the wrong answer.
Use the NULL-safe `(a IS NOT 'x' OR b IS NOT 'y')`.
The damage is usually permanent rather than transient, because the compensating writer is itself guarded on the stale value being NULL — see [[a-guard-must-read-the-value-the-crash-read]].

Also: the trigger set must be installed in ONE transaction AND declared clear-before-set, because a statement-by-statement schema exec has no transaction, so an interrupted boot leaves a PREFIX — and a set trigger with no clear trigger is corrupting, not merely incomplete.
