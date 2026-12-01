---
name: per-file-isolation-cannot-reach-a-shared-database
description: A test runner's per-file isolation is in-process and cannot reach an EXTERNAL shared resource, so files pointed at one database interleave and the failures all name foreign keys, duplicate primary keys, deadlocks and spent ceilings rather than the subject; the control is ONE file in TWO processes at once, and the isolation rule goes in ONE helper
metadata:
  type: reference
  scope: global
---

A runner that gives every test file a fresh module registry and a fresh sandbox gives it NOTHING of the sort for a database, a queue, a cache or a scratch directory. Those live outside the process, so two files pointed at one of them are in each other's state, and the usual shape is a `beforeEach` that TRUNCATEs or clears "its" tables landing in the middle of a sibling's case.

**Read the failure vocabulary first.** Contamination of an external store does not report itself as a contradiction about the subject. It reports as foreign keys violated, duplicate primary keys, `deadlock detected` (two transactions, which one actor cannot produce), and a rate limit or quota that is already partly spent (`admission 238 of 300 was refused`). Not one of those sentences mentions the behaviour under test, so each finding read alone looks like a product defect in whatever file it landed in.

**The control is the file against ITSELF, in two processes.** Measured 2026-11-19 in the `your-project` repository, running one 93-test file twice concurrently against one Postgres database:

- without isolation: process A **55 failed / 38 passed**, process B **47 failed / 46 passed** — 10x one foreign key, 9x one primary key, 4x `deadlock detected`, two spent ceilings;
- with isolation: 4 samples, 8 processes, **93 passed every time**, and the four database-gated files together in two processes gave 126 passed each.

That pair is what makes a green run evidence. The same file run ONCE alone had already gone green on one sample and red on another, so "it passes alone" is not a measurement of anything, and re-rolling a shared-resource suite until it is green proves only that the race did not fire.

**The blast radius is wider than the suite.** One test database is usually shared by every checkout on the machine, so any sibling worktree running the suite is a second actor too. That is why making the runner SERIAL is not the fix: it answers the within-suite case and leaves the across-checkout case open. A per-process namespace — a Postgres schema via `?options=-c search_path=<name>`, a table prefix, a tmpdir — answers both.

**One helper, not one copy per file.** Where some files have already adopted the isolation, expect the spellings to differ and the differences to matter: in this repository two built the connection parameter with `encodeURIComponent` while a third hand-wrote `-c%20search_path%3D`, and two minted a per-process name while the third used a FIXED one. A fixed namespace name is the across-checkout form of the very bug, since two runs each destroy the other's. Extract the rule once and have every file read it; four copies of one rule is three chances to drift. Build the name as `<validated prefix>_<pid>_<base36 time>` so its safety for string-interpolated DDL is a property of its construction rather than a check at the point of use, and do not reach for `URLSearchParams` to assemble the parameter — it writes a space as `+`, and a reader using `decodeURIComponent` turns that into a literal plus sign, so the value reaches the server malformed.

A fresh namespace per process also RETIRES any repair a file carried for its own leftovers (an undone column rename, a stale row): `DROP SCHEMA IF EXISTS … CASCADE` then `CREATE SCHEMA` under a never-used name means no run meets another run's state. Say so where the repair was, rather than deleting it silently. What it does not retire is the orphan a killed run leaves behind; that is inert, and a sweep of stale namespaces is a destructive operation against a store other checkouts share, so record it instead of building one.

