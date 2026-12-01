---
name: a-function-quantifying-over-a-final-population-fails-mid-build
description: A helper that loops over a FINAL population is called at every intermediate stage of a staged build, so one added member breaks every earlier stage at once
scope: global
metadata:
  type: feedback
---

A helper that quantifies over a declared population — every index, every table, every registered route — is usually called at each STAGE of a staged build as well as at the end.
Adding one member whose subject only exists at a later stage therefore breaks every EARLIER stage, all at once, and the red accuses the stages rather than the member.

Measured 2026-11-29 in your-extension-project: `createIndexes` loops over `INDEXES` and each of four migrations calls it in turn.
Adding `delivery_command_account_state`, whose table migration 4 creates, made migrations 1 to 3 throw `no such table`, and **20 of 22 cases in the new test file went red simultaneously** while the two pure ones passed — which reads as a broken new module, not as a one-line population change.

Three rules follow.

**Gate on a LIVE PREDICATE, never a written name.**
Ask the world whether this member's subject exists yet (`select name from sqlite_master`), because a list of exempt names needs editing by the next member and reads green while skipping a member whose subject was simply deleted.

**Make the stage a REQUIRED parameter, not a default**, when the two answers are opposite and the dangerous one is silent.
A mid-build call that skips a member is correct; the END call that skips one is the defect, and here it would leave a query doing a table scan, which changes speed and never answers, so nothing downstream ever reports it.
Keep the strict pass byte-for-byte as strict as the function was before the parameter existed, so the change adds a tolerance and removes no guarantee.

**Reconcile the population's count BY NAME in the same change.**
Such a helper usually sits beside a floor assertion (`assert.equal(INDEXES.length, 6)`) whose only job is to catch a subtraction that leaves no diff line.
Raise it and say in the comment which member was added and that none was lost, because the loop above it already proves each member by name — `[[replacing-a-list-with-a-glob-changes-the-set]]`.

Related: `[[a-deliberately-exempt-member-breaks-every-population-guard]]` is the same guard meeting a member a process deliberately SKIPS; this one is the same guard meeting a member that does not exist YET.
