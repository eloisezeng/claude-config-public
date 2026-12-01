---
name: a-mutation-batterys-copy-list-can-outlive-the-repo-layout
description: A mutation harness holds TWO hand-typed pointers that go stale silently — the directories it copies and each mutant's file path — and when a package moves, the copy omits what the suites import so the POSITIVE CONTROL cannot pass and every mutant is invisible behind one exit 2, while mutants naming the moved files match nothing; derive the copy from version control, reconcile the derived set against the old list by NAME first, refuse an untracked mutant file before the control is paid for, and never scope a mutant to its own package without checking what imports across them
scope: global
metadata:
  type: feedback
---

A mutation battery is usually described by what it proves, so nobody re-reads the two lists it depends on.
Measured 2026-11-29 in your-extension-project: `scripts/mutate.py` had been unable to arm a SINGLE mutant for as long as the server's own suites had imported `shared/`, because `shared/` was not in its hand-typed `COPY` tuple.
Every run printed `POSITIVE CONTROL FAILED` and exited 2 before reaching mutant one.
Separately, 35 of its 105 mutants named `server/src/{wire,rules,formats}.ts` after that code moved to `shared/src/`, and nothing said so, because the control failed first.
Its fail-CLOSED design is the only reason this was never a silent green; a fail-open harness would have reported a clean battery.

**Derive the copy from version control, and reconcile before adopting it.**
`git ls-files -z`, failing CLOSED on an empty answer, replaced the directory list.
Replacing a hand-typed list with a derived one fixes additions and silently drops members (`[[replacing-a-list-with-a-glob-changes-the-set]]`), so count both sides by NAME first: of the 77 files the old list placed, 0 were untracked, which is what licensed the swap.
The whole tracked tree was 428 files and 6.1 MB against 63 MB of `node_modules` per package, so copying everything costs nothing and there is no list left to drift.

**Refuse an untracked mutant file by name, before the control is paid for.**
A mutant whose file is absent raised `FileNotFoundError` from inside the loop, which is a crash and not a verdict.
It is the same class as MISARMED and belongs in the same report, checked up front.
Prove it both ways: a probe mutant naming a retired path must exit non-zero WITH that path printed, and the real set must give an empty absent list.
The sibling half is the `find` TEXT drifting while the file stays right — seven of the 105 matched nothing, each off by a few characters — so the cheap structural guard is a MISARM-ONLY pass that counts every mutant's text in its file with no copy built and no suite run, wired into the per-commit checks so a mutant goes stale with a red on the commit that staled it.

**Do not scope a mutant's suites to its own package without measuring the imports.**
That design is the obvious one and it was unsound here: the extension's unit suite imported `server/src/http.ts`, both conformance suites imported a shared sweep, and one extension test shelled out to the Python reference.
The evidence was immediate — the new mutant in `shared/src/rules.ts` was killed by the SERVER's conformance suite.
