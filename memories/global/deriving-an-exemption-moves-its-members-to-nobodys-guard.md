---
name: deriving-an-exemption-moves-its-members-to-nobodys-guard
description: Replacing a hand-written exemption with a derived one hands its members to the OTHER guard, whose population may not reach them, so both guards exit 0 over files nobody runs
metadata:
  type: feedback
scope: global
---

Two guards split one population between them: the first EXEMPTS what belongs to the second.
Widening the first's exemption from a hand-typed name to a derived predicate is the right fix and silently creates a second defect, because the first guard's exemption is a CLAIM about the second's coverage and nothing checks it.
Measured 2026-11-30: `check-test-globs.mjs` exempted `extension/test/e2e` by name, a sibling directory with a Playwright config of its own reddened it, deriving the exemption fixed that — and `check-projects.mjs` scoped its population to `test/e2e`, so the two probe specs became exempt from one guard and unjudged by the other, with BOTH exiting 0.

**Why:** a guard reports the members it judges and is silent about the members it skipped, so the hole is invisible from either side. A derivation makes the exempt set grow by itself, which is the point, and every new member lands in that hole by default.

**How to apply:**
- MEASURE the other guard's population before deriving anything: read the directory it walks, not its docstring. "Judged by X" in a comment is a claim about one route.
- Put the predicate in ONE module both guards import, never a copy each. The module must not be a guard: importing a script whose body judges the tree runs it and can exit non-zero.
- Assert the COVERING INVARIANT on the real tree, with a non-vacuity floor — every exempt directory has a subject, and there is more than one exempt directory. One deleted line otherwise re-opens the hole with both guards green; that assertion was the sole killer of the mutant deleting it.
- A self-test driving the predicate with fake directory entries does NOT test that the walker CALLS it. Export the traversal and drive it on a scratch tree: a mutant replacing the call with `false` passed all five predicate cases and died only to the traversal cases.
- Put each guard's `--selftest` in the mutation battery's suite list. A guard no suite reads is a file where every mutant reads SURVIVED.
- Expect a sibling seat to have landed the same fix while you wrote it. Take THEIRS verbatim for the shared file, keep only the half they did not do, and say so — see [[a-ci-red-may-be-a-sibling-fix-already-on-main]].

Related: [[a-deliberately-exempt-member-breaks-every-population-guard]] · [[replacing-a-list-with-a-glob-changes-the-set]] · [[a-guard-must-be-satisfiable-not-just-failable]] · [[a-mention-is-not-a-property]]
