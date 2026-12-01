---
name: a-unique-index-message-prefixes-its-wider-sibling
description: SQLite names a UNIQUE refusal by its column list, so a substring classifier for an index on (a) also matches a new index on (a, b)
metadata:
  type: feedback
  scope: global
---

SQLite reports a UNIQUE refusal as `UNIQUE constraint failed: t.a` for an index on `(a)` and `UNIQUE constraint failed: t.a, t.b` for one on `(a, b)`.
The second message begins with the first, so a classifier written as `message.includes("UNIQUE constraint failed: t.a")` starts matching the wider index the day somebody adds it, and the handler answers the OLD index's refusal for the NEW rule's violation.

**Why:** measured in `your-university_scheduler` on 2026-11-28: a new index on `account_email (account_id, address)` made the existing one-backup classifier (`account_email.account_id`) answer `backup-exists` for a student adding their own school address.
When both rules refuse one insert, the engine reported the wider index.
A review also showed that an OLD worker running against the NEW index mislabels the refusal during the window between migration and upload.

**How to apply:** before adding a unique index, grep every `includes("UNIQUE constraint failed: <table>.<leading column>")` and test the wider message FIRST, excluding it from the narrower classifier.
Pin the pair head to head on the engine's two real messages, captured from the engine, never typed.
Where one insert can violate both, read the row back to choose the sentence, and treat a row that vanished before the read as a third outcome (re-run once, then say only that the state changed).
Related: [[two-rules-refusing-one-input-need-a-separating-band]], [[a-refusals-code-can-arrive-by-the-wrong-route]].
