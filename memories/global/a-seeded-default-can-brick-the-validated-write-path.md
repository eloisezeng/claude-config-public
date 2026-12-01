---
name: a-seeded-default-can-brick-the-validated-write-path
description: "A whole-document write surface that validates every key is locked by ONE legacy value its own validator refuses — and the writer of that value is usually an unvalidated sibling (a boot backfill, a seed, a migration) that predates the validator; repair through the product's own clear/reset path, never a third state you invent"
metadata:
  node_type: memory
  scope: global
  type: feedback
---

A route that posts a WHOLE document and validates every allowlisted key on it has a failure mode
that a single-key route does not: one value it refuses locks every save, including saves that never
touch that key.
The writer of that value is normally an unvalidated sibling — a boot backfill, a seed, a migration,
an import — which wrote it before the validator existed, or writes it on every deploy regardless.
So the symptom is a 400 naming a field you were not editing, and the field's own history, not your
payload, is the subject.

Measured 2026-11-22 on `your-other-project`: `POST /api/companies/<slug>` with `op:'config'`
answered `400 buyingAppraiser must be one of … or empty to clear` for a write that only set three
price keys.
`route.ts:218-224` validates every `SETTABLE_STRINGS` key with
`typeof v !== 'string' || !spec.validate(v)`, and `manifest.ts:1604` carries
`buyingAppraiser: null` in `configDefaults`, which `installPlugins` backfills into any company
missing the key on every deploy.
The Agents page config editor had therefore been refusing EVERY save on the live company — and the
same route's own comment, four lines below the string loop, says the NUMBERS are *clamped rather
than rejected* for exactly this reason: "a range rejection would lock every future save behind one
legacy out-of-range value".
The policy was written down and then not applied to the sibling loop.

**How to apply.**
When a validated write is refused over a field you did not set, read the stored value and find its
WRITER before touching the payload — `[[a-validated-write-surface-has-an-unvalidated-sibling]]` is
the same pair of surfaces seen from the other side, where the unvalidated one lets bad data in
rather than locking the good path out.
Repair through the product's own clear or reset route, and work out which states that route can
actually produce: here `setConfigString` with an empty value DELETES the key, so the product's
reachable states were "absent" or one of five keys, and `null` was a state no write surface could
produce — which also makes `''` a third state I would have been inventing.
Prove the repair moves no answer EXECUTABLY, with a control that DOES move one: every reader went
through one boundary parse, so absent and `null` both resolved to the same disposition across all
five subjects, while a real key changed them.
A comparison with no moving control is green for free.
Then file the write-side fix as its own item — clearing the value by hand works today and the
backfill re-adds it on the next deploy, so the instance is fixed and the class is not.
Pin whichever fix lands through the REAL boot path, because a resolver-level test passes either way
— `[[verify-claims-against-artifacts]]`.
