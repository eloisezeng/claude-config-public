---
name: a-new-members-obligations-live-outside-your-diff
description: Adding a member to a counted population (a config key, a table, a prompt file, a producer) puts every guard that COUNTS that population in the blast radius — none of them in the files you edited — so an edited-files blast radius is structurally blind and only the full suite finds it
metadata:
  type: feedback
scope: global
---

A change that adds a MEMBER to a population the repo counts somewhere — one more config key, one
more table, one more prompt file, one more producer — owes work in files it never touches.
Every guard that quantifies over that population changes verdict, and **not one of them is in the
set of files you edited, imported, or could reach from your diff.**

**So a blast radius derived from the files you changed is blind to this class by construction.**
It is the one class where "I ran the affected tests" and "I ran the tests" differ for a reason no
dependency graph can show you: the guard depends on the WORLD's count, not on your module.
Derive the radius from the POPULATION instead — grep for what counts config keys, tables, lanes,
prompt files — and run the full suite at the arc's last commit regardless.

**Its sibling half: a trap documented for one member applies to the next member too.**
A file carrying a comment explaining why member X is handled a particular way is stating YOUR
precondition, not recording history. Read such a comment as a live rule about anything you add to
that file, because the author who wrote it is not the author who will trip over it.

Measured 2026-11-24 on the merged buyer-search arc (`your-other-project`). Thirteen tasks, every one
landed red-first with its mutants proved armed where the consumer reads, verified throughout by
SCOPED runs — "the 12-file blast radius, 256 green" — and declared COMPLETE and PUSHED. The first
full-suite run of the whole arc, taken by the next session, was RED: **22 tests in 16 files, zero of
them inside that 12-file radius, all from exactly two new members** — a pair of `configDefaults`
keys (187 -> 189 broke six key-count goldens, one of them a byte-for-byte boot-backfill pin whose
claim the arc had falsified rather than bumped) and one new table (four schema censuses: a table
policy, a column-class golden, a `sqlite_master` golden, a boot pin). Four more censuses had simply
gained an undispositioned member: a prompt file, a producer set, a rebrand-lane site, a copy
placeholder.

The sibling half was measured in the same diff. `src/core/schema.sql` carries a comment explaining,
in detail, that `openDb()` execs the whole file in ONE `db.exec` BEFORE `migrate()` runs, so an index
on a migrate-added column throws "no such column" and takes the entire schema application down — and
says that is why `idx_ai_reservations_open_domain` is created by `migrate.ts` alone. The same commit
added `idx_ledger_domain_type` to that file, on a migrate-added column, four lines below that
comment. A legacy-database boot pin went red. The live database happened to carry the column already,
so it was not a live boot crash, which is luck and not design.

Related: [[a-subset-run-is-not-a-suite-run]], [[a-derived-population-guard-reddens-when-the-world-moves]],
[[test-migrations-through-real-boot-path]], [[config-default-guards-are-key-set-not-value]],
[[a-codebase-may-have-rejected-your-fix-in-writing]], [[replacing-a-list-with-a-glob-changes-the-set]].
