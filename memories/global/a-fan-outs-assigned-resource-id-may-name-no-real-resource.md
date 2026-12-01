---
name: a-fan-outs-assigned-resource-id-may-name-no-real-resource
description: A fan-out that hands each seat a resource identifier (a port band, a database name, a lock slot, a tmp prefix) can hand out values the resource's own reader refuses — run the identifier through that reader ONCE before the suite, and when the value's SHAPE is wrong, measure every sibling's file before repairing your own line, because the dispatcher's rule is the defect
scope: global
metadata:
  type: feedback
---

A dispatcher fanning work across parallel seats usually assigns each one an identifier so the seats do not collide: a port band, a schema or database name, a lock slot, a scratch prefix.
The identifier arrives in the task file as a bare line — "E2E port base: 7600" — and it reads as settled configuration.
It is a CLAIM about a table the dispatcher did not read.

**The refusal is reported as your branch's test failure, not as a configuration error.**
The reader that validates the identifier usually lives inside the test harness, so it throws during a test, and the runner attributes the throw to the test that was running.
Measured 2026-11-30 in `your-extension-project`: `extension/test/support/local-servers.ts` assigns bands F=5200 and G1..G8 at 5600-6400, `portBase()` refuses an unset value AND any value the table does not assign, and the seat's task file said 7600.
The result was nine red tests with names like "a read call end to end", "R-218: first contact is refused", "the server binds a port inside this run's own band and no other" — every one of them carrying the same `ext_PORT_BASE is not set` error in its body, and none of them naming configuration in its title.
A seat reading only the failing NAMES debugs the wire client.

**Run the identifier through its own reader once, before the suite.**
One call that resolves the value and prints it costs seconds and converts a whole red suite into one line.
Do it before the first full run, not after the first red, because the first red is where the wrong attribution gets written down.

**When the shape is wrong, the dispatcher's rule is wrong — measure every sibling.**
A single out-of-range value looks like one seat's typo and invites you to fix your own line.
One grep across all the task files settles whether it is a rule: `grep -H "E2E port base" ~/.claude/ops/handoff-*wave1-*.md` returned 7100, 7200, 7300, 7400, 7500, 7600, 7700, 7800, 7900 for nine seats against a table whose highest band is 6400.
Not one of the nine could run the suite it was told to run, and each would have attributed its own refusal to its own branch.
That is a finding about the fan-out, filed as its own lane, and it is invisible from inside any single seat.

