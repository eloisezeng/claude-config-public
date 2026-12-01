---
name: a-declared-return-type-is-the-exhaustiveness-check
description: Removing a union member handled by a switch is gated by the function's declared RETURN type, not by a `default:` arm — and narrowing the union instead gives the compiler census that shows whether a plan split one closure across two commits
metadata:
  type: feedback
scope: global
---

A plan said removing a `case` label could not break its action union, "because the reducer has no
`default:` arm and no `never` exhaustiveness check, so the union may keep a member no case handles".
Both halves were false. The function was declared `(s: PlayerState, a: PlayerAction): PlayerState`
and every case returned, with no trailing `return s`, so a member with no case is exactly what
TypeScript refuses: `TS2366: Function lacks ending return statement and return type does not include
'undefined'`. **No `never` check is needed — the declared return type does that work.** Reach for
this whenever a plan argues that a switch is non-exhaustive by construction: check the return type
before believing it, because the usual tells (`default:`, an `assertNever`) are absent in exactly
this case.

**Then narrow the union rather than keeping the case, and READ THE CENSUS.** Adding the member to
the existing `Exclude<Command, …>` turned one error into a list of every site that still supplies
it — a terminal `dispatch(cmd)`, a component test, and a per-type sample record in a manifest test.
That list is the thing worth having: the first site WAS the next task's own feature branch, which
means the union narrowing and that branch are ONE compile closure, and the plan had put them in two
commits. The same rule that forces an interface's new member to land with every implementation at
once runs in reverse — **a union that LOSES a member must lose it in the same commit as every site
that supplied it.** A task split that violates that cannot satisfy "the tree compiles and the suite
is green at every commit", and the compiler is what tells you, in one run, before any of it is
written.

When the two halves genuinely cannot merge (the later one needs a component the order has not built
yet), hold the tree green with a no-op case that is LABELLED as a one-commit scaffold, says which
task deletes it and why it exists, and states why it is unreachable in production. An unlabelled
no-op case cannot be told apart from the implementation. Record the deviation in the plan and give
the later task the compiler's site list, so it is a census it inherits rather than one it rediscovers.

Two smaller measured traps from the same change. **Deleting only a case's `return` line makes it
fall THROUGH into the next case** — captions would have toggled the webcam — and no test caught it
because nothing dispatched the command; reading the post-edit switch did. **A field leaving a
persisted type needs a delete on BOTH paths**: the write-path delete stops it being re-persisted,
and only a read-path delete stops an already-stored key being spread back onto the live object, so
`"field" in state` stays true until both land. See also
[[a-shared-choke-point-cannot-carry-a-bare-refusal]], and [[a-plans-test-and-its-implementation-are-two-claims]].
