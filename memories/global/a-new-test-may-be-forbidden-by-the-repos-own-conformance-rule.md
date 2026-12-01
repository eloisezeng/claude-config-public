---
name: a-new-test-may-be-forbidden-by-the-repos-own-conformance-rule
description: A test can pass standing alone and still be refused by a repo rule that only the full suite evaluates, so grep the conformance rules before adding a subprocess, an ambient read or a filesystem walk to a test
scope: global
metadata:
  type: feedback
---

A test that uses a subprocess, an ambient resource or the filesystem may be forbidden by the
project's OWN test-conformance rule, and that rule lives in a sibling test file where neither
the typecheck nor running your new case can see it.

I added a census case that called `git ls-files` to derive its population. It passed 6 of 6
standing alone. The full suite then exited 1 on
`extension/test/unit/shared-contract.test.ts`'s "no test shells out to git", whose own comment
gives the measured reason: the mutation battery copies the tracked files to a temp dir with no
`.git` in it, so a git-using case fails for the POSITIVE CONTROL and every mutant at once —
the one failure mode that cannot be told from a kill. Two cases had already wedged the battery
that way once, which is why the rule exists.

**Why:** the rule is prose plus a regex in another file, so it is invisible to the compiler, to
a scoped run of your own case, and to a reviewer starting from your diff. The rejection was
written down before the test was written.

**How to apply:** before giving a test a subprocess, a clock, an env read or a directory walk,
grep the test tree for rules quantifying over test files (`trackedFiles()` filters, "no test
…" titles, vocabulary guards) and read what each forbids and why. Then ask whether the project
already owns the capability: here `shared/node/disk.ts`'s `trackedFiles`/`trackedText` are the
sanctioned answer and work inside the mutation copy. Where the sanctioned helper cannot answer
the question your test needs — `trackedFiles()` cannot see an unstaged file — UNION it with the
unsanctioned source rather than replacing it, and say in the test why both are present.
Re-control the test after such a rewrite, because the population code is new rather than
adjusted. See [[a-codebase-may-have-rejected-your-fix-in-writing]] and
[[a-mutant-must-arm-where-the-consumer-reads]].
