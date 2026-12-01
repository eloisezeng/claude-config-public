---
name: a-normalising-filter-in-front-of-a-rule-needs-a-head-to-head
description: a filter added in front of a guard's predicate to kill false positives can delete the shape the guard exists to find, and the tree's own answer is identical either way, so only the new predicate run against the OLD one on constructed input can see it
metadata:
  type: feedback
  scope: global
---

When a guard reports a false positive, the cheap repair is a NORMALISING FILTER in front of its
predicate — blank the quoted spans, strip the comments, drop the generated files, fold the
whitespace. That filter can silently delete the very shape the guard exists to find, and **no test
over the real tree can see it**: a clean tree reports zero hits before and after, and the red phase
against the unfixed parent reports the same count, because the deleted shape carries no instance
there either.

**Why:** the filter is justified by the input it was built from, and its scope is wider than that
input. The verdict over the tree is therefore insensitive to the change in both directions, which
is exactly the condition under which colour proves nothing.

**How to apply:** any commit that adds or widens a filter in front of a rule owes a HEAD-TO-HEAD
comparison — materialise the PREVIOUS version of the predicate (`git show <parent>:<file>` into a
scratch module, imported by path), run both over a table of constructed shapes with a written
expected answer per row, and report `wrong` as a count. Every row where the old rule said yes and
the new one says no is a narrowing: argue each as a FIXED false positive or an ACCEPTED bound, in
writing, and give each a control in the file. Ask of the filter's domain what the language actually
does there, because that is where the hole is: a double-quoted span is EXECUTABLE in shell (`"$( … )"`
runs a whole pipeline) while a single-quoted one is not, so blanking both alike is correct for one
and blind for the other.

Measured 2026-11-21: blanking quoted spans settled three false positives in a `pipefail`/`grep -q`
guard and created one false negative that hid the detector's own defect written as
`x="$(cmd | grep -q p)"` — the quoting `shellcheck` pushes authors toward, in a repository where
`shellcheck` is a required check. The guard's 32 tests passed, the tree reported zero, and the red
phase against the parent still reported exactly 18 sites. The head-to-head found it on the first
row; the repaired predicate then scored 0 wrong over 18 shapes, with the only four differences from
the parent being cases where the PARENT was wrong.

Related: [[normalizing-a-fixture-can-delete-a-branchs-only-case]] ·
[[a-guard-must-be-satisfiable-not-just-failable]] · [[a-mention-is-not-a-property]] ·
[[a-pipefailed-grep-q-makes-the-passing-branch-unreachable]]
