---
name: a-belt-and-braces-repeat-makes-the-first-call-unobservable
description: "a call deliberately repeated downstream 'so the obligation is met whichever one a future change forgets' makes the FIRST call's absence invisible to every outcome test, so a mutant deleting it SURVIVES a green suite; pin the obligation per site, quantified over every member of the population and gated on a LIVE predicate, so the next member is covered the day it is written"
metadata:
  node_type: memory
  scope: global
  type: feedback
---

A pattern that looks like diligence — "I call this twice so the obligation is met whichever of the
two a future change forgets" — deletes the only state in which the first call's absence is
observable. Remove the first call and the second one repairs the world before any assertion runs,
so every outcome test stays green and a mutant armed at the first call reports SURVIVED. The
survival is a correct report about the suite, not a weak test: no outcome test could have seen it.

Measured, 2026-11-30, in a SQLite store with one boot path. Each migration called
`createIndexes(db, "mid-migration")` and the boot path called `createIndexes(db, "boot complete")`
again afterwards. Dropping the call inside the newest migration passed 13 of 13 cases in that
file. The repository had already measured the same thing one version earlier and written it in a
comment — "with that call removed the whole unit suite passes 448 of 448" — and had pinned it only
for the one migration whose back-fill made the ORDER load-bearing, so the newest migration arrived
with no case at all.

**What to do.** Do not write a contrived outcome test. Pin the obligation at the SITE, quantified
over every member of the population, and derive the scope from a live predicate rather than a
written list:

- Drive each member in turn and assert the obligation immediately after it returns, before the
  downstream repeat can run. Here that meant calling each migration directly against one
  connection and asserting that every index whose TABLE now exists also exists.
- Gate on the live predicate — does this member's subject exist yet — never on a list of names,
  because a written exemption needs editing by the next member and reads green while skipping one.
- Add a non-vacuity floor, so a run in which nothing was ever in scope cannot read green.
- Take the negative control FIRST: assert the population is empty before the first member runs,
  so every presence afterwards is some member's doing.
- Re-arm the mutant and require the quantified case to be the one that fails.

**Why the per-site version is the one worth having.** The downstream repeat is usually correct and
should stay; what it costs is a per-member case. Quantifying covers the member that does not exist
yet, which is where this class actually lands — the obligation is per-member and the omission
arrives with the next one, authored by someone who read a green suite.

Related: [[a-new-first-guard-retires-the-old-ones-coverage]] is the mirror image, a guard ordered
in FRONT taking the coverage of the one behind it. [[a-surviving-mutant-may-mean-the-property-is-unobservable]]
is the general question to ask first; this is one named mechanism that answers it, and the answer
is a structural case rather than an intent comment.
