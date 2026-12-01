---
name: changing-a-rows-identity-retires-every-unscoped-statement
description: Narrowing or widening a table's PRIMARY KEY silently re-points every statement that relied on the old key's uniqueness, and the compiler and the tests see nothing
metadata:
  type: feedback
  scope: global
---

A row's identity is a load-bearing fact that every statement about that table relies on without saying so.
While `request_id` was the primary key, `update ... where request_id = ?` named exactly one row, so the statement was correct and needed no scope.
The moment the identity became the pair `(actor_key, request_id)`, the same statement named SEVERAL rows, and it became a write into other actors' rows plus a primary-key collision that aborted the whole enclosing transaction.

Nothing catches this class.
The SQL is a string, so the typechecker reads nothing; the statement is unchanged, so no diff line points at it; and every existing test passes, because each test's store holds one row per identifier and therefore cannot tell a scoped statement from an unscoped one.
The measured instance was a sign-in whose re-key let one sender block another sender's sign-in by reusing one identifier, found by a commit-time security review rather than by a suite of 179 tests.

So when a migration changes a key, do not read it as a schema task.
Grep every statement naming that table, classify each by whether it relied on the OLD key's uniqueness, and scope each one to the full new identity in the same change.
Then give the fixture a SECOND row sharing the old key, which is the state no prior fixture could reach and the only state where a scoped statement and an unscoped one disagree.
Where the collision is now reachable, decide what the colliding row does — `update or ignore` leaving it in place is usually honest, and an aborted transaction never is — and expect the new identity to make a cross-tenant read, a take-over and a write all reachable from one sender-chosen identifier.
