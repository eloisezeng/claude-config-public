---
name: a-multi-column-invariant-has-no-statement-to-census
description: when a state is defined by two columns together, no grep finds its writers — the pair can be written by constants, across a line break, or across two statements in one transaction, so make the derived value a TRIGGER on the table instead of stamping it at each call site
metadata:
  type: feedback
scope: global
---

When the state you care about is a CONJUNCTION of columns (`status='passed' AND workflow_state='CLOSED'`, `archived AND paid`), asking "which code writes this state?" has no answer a search can give, and a hand-written writer list reads complete while missing the busiest path.
Three independent reasons, all measured on one table in one afternoon:

- **The values arrive as CONSTANTS.** `retireCaughtLaneRows` writes `SET status = ?, workflow_state = ?` bound to `RETIRED_STATUS`/`RETIRED_WORKFLOW_STATE`, so no literal search sees the pair.
- **The statement spans LINES.** Its `SET` sits on the line after `UPDATE dp_domains`, so a line-oriented grep — which is what `grep -rn "UPDATE <table>" | grep "SET.*col"` is — misses it. That same census found 70 statements across 26 files and still missed this one, which is the proof rather than an aside.
- **The pair is written by TWO statements in ONE transaction.** One function wrote `workflow_state='CLOSED'` through a pointer helper and `status='passed'` forty lines later in the same `db.transaction`. NO single statement carries the conjunction, so a census looking for one cannot find the path that produces the state most often.

A raw `ssh`-and-`UPDATE` by an operator, and committed one-off scripts, sit outside any compiler census as well — and the CLEAR direction (leaving the state) needs the same coverage as the enter direction, or a row keeps a stale derived value and a later rule reads it as still true.

**So do not stamp the derived value at the call sites. Make it a property of the TABLE**: an `AFTER UPDATE OF <cols>` trigger that sets it when the conjunction becomes true and `NULL`s it when the conjunction becomes false, plus an `AFTER INSERT` trigger for a row born in that state.
It is total over every writer, present and future, and it needs no rename-for-census and no reviewer to be exhaustive.
Five properties to test rather than assume: entering from any prior state stamps once; leaving clears; a later write that LEAVES the row in the state does not re-stamp (the `IS NULL` guard is what makes it idempotent, so arm a mutant that drops it); an INSERT already in the state is covered; and the clear direction is proved by a mutant that removes the clear trigger.
Two costs to measure rather than wave at: the trigger fires once per ROW, so time it against the widest multi-row writer, and a declared-DDL table rebuild DROPS a trigger exactly as it drops an `ALTER`-added column — so ship it in the schema file AND the migration, pinned by a test through the real boot path.

This is [[encode-the-invariant-in-the-shape-not-another-guard]] applied where the compiler cannot help, and the census half is why [[census-a-signature-change-by-the-symbol]] does not reach it: there is no symbol.
