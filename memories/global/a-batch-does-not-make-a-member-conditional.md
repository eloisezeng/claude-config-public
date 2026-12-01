---
name: a-batch-does-not-make-a-member-conditional
description: A transaction runs EVERY statement it is handed, so "both effects in one transaction" does not make the second conditional on the first winning — the condition has to travel INSIDE the dependent statement, keyed on the pre-transaction state, with that statement placed FIRST so the transaction's own write cannot satisfy it; and no symmetric fixture can see the defect, because the loser's write is absorbed by a conflict clause in one direction and writes nothing in the other, so the fixture that discriminates is the ASYMMETRIC pair of racers choosing differently
scope: global
metadata:
  type: feedback
---

A spec that says "the winner writes the plan in the same transaction" reads as though the transaction is the mechanism.
It is not.
`batch()`, `BEGIN`/`COMMIT`, and every fixed array of statements run **every member they are given**, so a racer whose conditional stamp matched zero rows still executes its own payload write inside its own transaction.

**Put the condition inside the dependent statement**, keyed on the state as it was before the transaction:

```sql
INSERT INTO plan (...) SELECT ?, ?, 1, ?
 WHERE EXISTS (SELECT 1 FROM account WHERE id = ? AND initialized_at IS NULL)
 ON CONFLICT (account_id) DO NOTHING RETURNING version
```

**The ORDER is then load-bearing and invisible.** Both members read the same `IS NULL`, so with the stamp first the transaction's own write satisfies the payload's condition and every racer writes. With the payload first, exactly the racer whose transaction commits first sees the pre-state, and that is the same racer whose stamp then matches one row. Nothing about either response can see this, so assert it off the recorded statement texts — and count the `batch()` calls, because two separate awaits answer byte-identical bytes on the happy path.

**Do not key the condition on a timestamp both racers could share.** `initialized_at = ?now` admits two racers in the same millisecond; `IS NULL` is a state only one of them can observe.

**The discriminating fixture is ASYMMETRIC.** Two racers choosing the same thing prove nothing: in one direction the loser's write is absorbed by `ON CONFLICT DO NOTHING`, and in the other there is nothing to write. Make the winner choose the option that writes NOTHING and the loser choose the one that writes, then assert the store is still empty.

Keep the conflict clause anyway, and write the fixture that makes it observable — the state where the payload row already exists while the flag is still unset is usually reachable by an ordinary earlier write, and without that case a mutant deleting the clause SURVIVES while production throws a primary-key violation in a user's face.

