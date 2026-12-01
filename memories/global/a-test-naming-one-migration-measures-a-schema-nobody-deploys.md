---
name: a-test-naming-one-migration-measures-a-schema-nobody-deploys
description: A test that rebuilds the consumer's input by NAMING one member of an ordered set measures a state no deployment has, and it fails OPEN
metadata:
  type: feedback
scope: global
---

A test that reconstructs its subject's input by NAMING one member of an ordered set
measures a state the real consumer never has.
The instance: three worker test files read `migrations/0001_init.sql` alone, while
wrangler applies the whole directory in filename order.

The red direction is the cheap one and the one you will see: add a column in a later
migration and those files red with `no column named <x>`, which reads as a defect in
your change rather than in the fixture.
The expensive direction is silent — such a file reads GREEN for a statement that only
works before the later migrations land, because the schema it built is the one that
statement happens to fit.

So when a red says a column, table or key is absent and you are confident you added it,
ask what the test built its world from BEFORE debugging the change: derive the set from
the directory, the query or `git ls-files`, and count both sides.
Two sibling files in the same suite had already derived it, so the disagreement was
inside one suite and nothing compared the two rules — which is the usual shape

Measured 2026-11-28 in your-university_scheduler: `agents/test_worker_schema.mjs` and
`agents/test_account_backup_email.mjs` globbed `migrations/*.sql`;
`agents/test_share_worker.mjs`, `agents/test_worker_plan.mjs` and
`agents/test_worker_session.mjs` named `0001_init.sql`, and all three reddened on a
nullable column added by `0006` — four assertions each, none about the change.
