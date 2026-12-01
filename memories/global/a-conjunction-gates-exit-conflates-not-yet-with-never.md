---
name: a-conjunction-gates-exit-conflates-not-yet-with-never
description: A done-check written as one && chain exits 1 both when the work has not landed and when a clause can never pass, so evaluate it clause by clause on BOTH sides before the irreversible step
metadata:
  type: feedback
scope: global
---

A `done-check:` line is normally one long `&&` chain of `git show <ref>:<file> | grep -q <symbol>`
clauses, and a chain's exit status is a single bit.
That bit is **1** in two completely different situations: the work has not landed on the target ref
yet, which is correct and expected, and one clause can **never** pass however well the work goes.
The two are byte-identical at the command level, so running the whole line and reading `EXIT=1`
tells you nothing you did not already know, and the broken-for-ever case stays invisible until
close time, where a broken check is indistinguishable from unfinished work.

**Evaluate every clause separately against BOTH refs — the target and your own head — and put the
two columns side by side.** A clause that refuses on the target and passes on your head is healthy
and discriminating. A clause that refuses on **both** is the defect: it can never pass. A clause
that passes on **both** is vacuous and says nothing about your change, which is worth reporting
even though it is not blocking.

Measured 2026-12-01: a nine-clause done-check's last clause read
`git show origin/main:extension/src/panel/main.ts | grep -q mountUnreadableRecords`.
The symbol was real but lived in `extension/src/panel/saved-records.ts`; `panel/main.ts` declared
no `mount*` function on any branch, so the clause refused against the branch's own head too and the
lane could never have been closed.
The per-clause table also showed two of the nine clauses already passing on `origin/main`, so they
tested nothing about that branch and seven carried the whole discriminating power.
Repair the clause to name the file that really declares the symbol **and** to require the
declaration (`export function <name>`) rather than any mention, since a comment satisfies a bare
symbol grep — then prove it both ways, and after the merge prove the chain can still refuse by
appending a clause that cannot pass.

Related: [[a-done-check-may-not-grep-a-symbol-that-does-not-exist-yet]] ·
[[a-declared-gate-command-may-never-have-been-run]] · [[a-done-check-runs-in-the-dispatch-directory]] ·
[[a-guard-must-be-satisfiable-not-just-failable]]
