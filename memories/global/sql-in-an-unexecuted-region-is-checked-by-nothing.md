---
name: sql-in-an-unexecuted-region-is-checked-by-nothing
description: "A SQL string inside a region no test runs is verified by NOTHING — not the typechecker, which cannot see into a string, not the suite, not review, not a green deploy; execute it against a real migrated schema instead"
metadata:
  node_type: memory
  type: feedback
  scope: global
---

A query written inside code no test executes — a `c8 ignore` operator half, a one-off script's `main()`, a branch only production reaches — is checked by **nothing**. The typechecker cannot see inside a string literal. The suite never runs the line. A reviewer reads a plausible column name and moves on. A green deploy says only that the file shipped.

**The repair is execution against a real migrated schema, not a better pattern.** Move the SQL out of the unexecuted region into a named function, and have a gate run it against a scratch database built by the project's REAL boot path (migrations plus plugin install), with a sentinel row so a too-wide `WHERE` is caught as well as a bad column. `db.prepare(sql)` alone validates column names without writing anything, so this is cheap. A script that is **dry by default** makes it nearly free: run its whole dry path and fail only on a SQL error, treating a clean not-found refusal as a pass — a scratch database legitimately holds none of its subjects, and seeding production's own row ids to silence that refusal will trip other guards for good reasons.

**Why (2026-11-03, your-other-project).** An operator script asked `FROM companies WHERE plugin = 'your-data-product'`; the table has `slug`, the spelling 35 other sites use. It failed on its FIRST contact with the live box — `SqliteError: no such column: plugin` — **after** 1,424 test files and 30,060 tests, two Codex review rounds, seven green required checks and a successful deploy had all passed over it. The gate written to fix the class then found a second instance within a minute: a sibling script selected `contact_email` from a table whose column is `contact`. Five more statements sat in the same unexecuted halves.

This is the measured case for live measurement catching what code review structurally cannot: the fact is not in the diff (`[[answer-five-written-questions-before-implementing]]`). It is also the same shape as `[[a-mention-is-not-a-property]]` one level down — a column NAME that merely looks right is not a column that exists — and each repair that stayed textual reproduced the defect: a reworded comment, then a hand-written scanner that failed open on a regex literal, then a grep in a shell gate that prose satisfied. Only parsing and executing held.

**How to apply:** when you write or review SQL, ask "what executes this line, and when?" If the honest answer is "production, first time", that is not tested. Prefer a gate that runs it; and prove the gate by restoring the original defect and watching it fail (`[[a-mention-is-not-a-property]]`, `[[verify-claims-against-artifacts]]`).
