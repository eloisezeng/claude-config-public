---
name: a-plans-cross-reference-table-may-name-a-task-that-does-not-do-it
description: A plan's "which task fills this value" table is a claim; check each row against the task heading it names, and the siblings decide whether it is one wrong row or a wrong table
metadata:
  type: feedback
scope: global
---

A plan's cross-reference table — "which task fills this value", "which task owns this
file", "which requirement this task discharges" — is a CLAIM written at a moment when the
tasks were still moving, and nothing in the document checks it. A task you are executing
cites such a row as its own justification, so the row reads as settled ground rather than as
something to verify.

Open the task heading each row names, and read what that task actually does. Then read the
SIBLING rows the same way, because the siblings decide the disposition: if they are exact, it
is ONE wrong row and your task inherits a real obligation nobody wrote down; if several are
wrong, the table was generated against an earlier numbering and the whole table needs
re-deriving before any task trusts it.

Measured 2026-11-29: a plan's five-questions table said task G7-2 filled "the catalogue
refresh interval". G7-2 drew one Template's page — it named a view file and four unrelated
requirements, and touched no setting. All four sibling rows (a poll interval, a lease, a
command ceiling, a sample bound) pointed at exactly the task that fills them, so this was one
wrong row. The consequence was not cosmetic: the requirement had TWO halves, the half the
executing task could keep and a server-side writer NO task supplied, and the wrong row was
the only thing that made the second half look owned.

Fix the row in the same commit as the work, file the unowned half as its own lane, and make
the missing writer a COMPILE-TIME obligation rather than a note: take the absent value as a
REQUIRED never-defaulted parameter, so every call site asks for it and no default hides the
gap — `[[a-gate-may-not-read-its-verdict-from-the-gated-party]]`,
`[[a-plans-derived-count-may-name-the-wrong-population]]`.
