---
name: a-new-refusal-reddens-only-the-rows-asserting-success
description: A fix that adds a refusal reddens only the rows asserting success; every row asserting that same refusal word now passes for a different cause
scope: global
metadata:
  type: feedback
---

A fix that adds a REFUSAL to a chain reddens only the rows asserting SUCCESS.
Every row asserting the refusal keeps passing while now reaching a DIFFERENT cause of it, so the red count UNDER-REPORTS how much of the suite the fix invalidated — and that is sharpest exactly where the vocabulary gives many causes one word, which is the design most of these chains have on purpose.

**Why:** the suite's colour is computed per row, and a row whose expectation is the refusal word cannot tell which check produced it.
So the rows that look fine are the ones that stopped exercising their own check, and the three that reddened are only the ones whose fixture happened to assert the write.
Measured: enforcing R-559 in a 21-row repair suite reddened THREE rows; the file's own header already said "one word for five causes … a single row reaching that word proves nothing about which check fired", and that sentence was the diagnosis of the rows that stayed green.
The cause was one fixture, `REPAIRED = {...CUSTOMIZATION, revision: 3}`: building a candidate by spreading the canonical record silently changes every field the new invariant protects, so all 21 rows reached the new refusal and only the success-asserting ones noticed.

**How to apply:** when a fix adds a refusal, do not read the red list as the work.
Re-point every row asserting that same word by proving it still reaches ITS OWN check — the control each such file already needs (one row that reaches the write) is what makes the refusal rows non-vacuous, so run it after the fix and expect some rows to need a new fixture rather than a new assertion.
Audit any fixture built by SPREADING a canonical object: the spread is what carries the invariant violation, and it is invisible in the diff because the fixture did not change.
