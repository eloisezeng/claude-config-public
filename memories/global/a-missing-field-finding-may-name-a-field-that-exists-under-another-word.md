---
name: a-missing-field-finding-may-name-a-field-that-exists-under-another-word
description: A finding that a fact "has no keeper" is usually a VOCABULARY miss, so read every existing field's documented MEANING and grep the requirement that joins the two words before minting a field
metadata:
  type: feedback
scope: global
---

A finding saying a required fact "has no field", "has no keeper" or "nothing stores it" is a claim about the SCHEMA, and it is routinely wrong in one specific way: the field exists under the requirement's OTHER word for the same fact.
The finding's own evidence hides it, because the evidence is a grep for the requirement's word, and a schema names fields after what they HOLD rather than after the sentence that asks for them.
A key enumeration in the finding then lists the real field among the others and reads as a refutation.

So before minting a field, read each existing field's documented MEANING, not its name, and grep the requirement set for the sentence that JOINS the two words — the one saying "an X carries a Y", which is what makes the two vocabularies one fact.
The field's own comment is often the whole answer and was written by whoever added it (measured: a lane said a Template format carried no field for "revamped from a userscript" and listed `credit` among the keys; `credit`'s own comment read "Non-null IS the fact that your-company rewrote this Template from an outside script", and R-508 said "A rewritten Template carries the credit block of R-294", so one requirement joined the mockup's words to the schema's).

The remedy differs from the one the finding prescribes, and that is the point of checking.
A new field needs a writer, a migration, a cross-version read and a wire change, and NONE of that is owed: the fix is ONE derived fact over the field that exists, derived and never stored a second time, so no flag can disagree with the value it summarises.
Pin it with a 2x2 over the field that decides AND the plausible wrong field, because the wrong reading is usually a sibling boolean that is true for some of the right rows: one row cannot refuse it and the 2x2 refuses it in both directions.
Make an ABSENT key raise rather than answer the negative, since absence means a build predating the key and the negative would state a fact nothing measured.

Expect to find a SECOND defect while you are there: a renderer that never saw a real value of that field reads it in the wrong shape.
The field's only test handed over a shape of its own invention, so nothing ever drew the shape the schema defines (measured: the same renderer drew the five-key credit object with `esc(credit)`, which is `[object Object]` for every real credited Template, against a requirement that all five facts are shown).

Related: [[a-codebase-may-have-rejected-your-fix-in-writing]] · [[a-test-fixture-may-not-invent-a-payloads-field-names]] · [[moving-an-answer-to-a-new-field-leaves-the-old-guards-reading-unanswered]] · [[a-fixture-helpers-default-pins-the-swept-axis]]
