---
name: an-alter-added-column-is-undone-by-a-declared-ddl-rebuild
description: Where a migrator reconciles the stored schema against a declared one, adding a column by ALTER arms its own deletion on the next boot, and a one-boot test is blind to it
metadata:
  type: feedback
scope: global
---

Where a migrator reconciles the STORED schema against a DECLARED one, an `ALTER TABLE … ADD COLUMN`
that does not also change the declared text **arms its own deletion on the next boot** — and the
ALTER is what arms it, because the ALTER is what makes the two texts differ.

The shape: the migrator compares `sqlite_master.sql` (or the equivalent) against a DDL constant and,
on ANY difference, builds a scratch table **from the declared text**, copies
`shared = newCols ∩ oldCols`, drops the original and renames. A column present in the stored table
and absent from the declared text is not in `shared`, so it is dropped, taking everything written to
it. Measured 2026-11-22: `rebuildTableToMatchDdl` governed both tables a plan proposed to ALTER, and
the review finding that caught it was the only thing between that plan and a column that deleted
itself one deploy later.

**Why:** the reconciling migrator is the very mechanism that makes hand-written ALTER legs
unnecessary, so reaching for one is both redundant and destructive. Change the DECLARED DDL and let
the established path migrate: the shared-column copy is what preserves existing rows, and the new
column arrives NULL, which is usually what a nullable addition wanted anyway.

**How to apply:**
- Before writing any migration leg, grep for a declared-DDL reconciler over the target table. If one
  governs it, the change is to the DDL constant **and every mirror of it** (a `schema.sql`, a parity
  test), never an ALTER.
- **Test TWO boots, not one.** A one-boot test passes on the ALTER version and is structurally blind
  to the boot that destroys the column — which is precisely why this class survives review. The
  second boot is the whole assertion.
- A rebuild DROPs secondary indexes, so assert every index the table's readers depend on still
  exists afterwards, not just the column — `[[schema-index-survives-table-rebuild]]`.
- Drive it through the REAL boot entrypoint against a legacy-shaped file; a fixture calling the
  migrator directly tests neither boot — `[[test-migrations-through-real-boot-path]]`.
- The general form is `[[enumerate-the-transforms-between-authoring-and-use]]`: the schema that ACTS
  is the one the reconciler rebuilt, not the one you authored, so check at the point of USE.
