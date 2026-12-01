---
name: a-text-derived-census-conscripts-what-you-write-into-the-document
description: A gate deriving its population by grepping a document conscripts any member you write into that document, so filing a record makes the gate demand a criterion for it and fail closed
metadata:
  type: feedback
scope: global
---

Where a gate derives WHICH members it must judge by grepping a document — a brief, a runbook, a
ledger — the census is a property of that document's TEXT and not of the real work. So the
document is not a record the gate reads past: writing into it CHANGES WHAT THE GATE DEMANDS.

The expensive direction is the quiet one. Filing a legitimate new record, in the punctuation the
census matches, adds a member the criteria table has no entry for, and a census that fails closed
on an unimplemented member then refuses FOR EVER. Measured 2026-11-30: naming one new lane key in
BACKTICKS in a seat brief moved a group's census from 8 lanes to 9, and the gate answered
`has no criterion; failing closed` with return 2 — so a group whose merge is ONE-SHOT became
permanently unsatisfiable, by an edit whose whole purpose was to record a question for the owner.

The same mechanism had already run the other way on the same file hours earlier: cutting that brief
from 89KB to 20KB dropped seven of eight backticked keys, the census fell to ONE, and the gate
exited 0 with two criteria unbuilt. One grep, two opposite failures, both silent.

So:

- Before writing ANY member name into a document a gate censuses, ask what the census matches on
  and whether your spelling is inside it. Punctuation is the whole difference.
- RE-RUN the census immediately after the edit and read the COUNT, never only the gate's verdict —
  a vacuous census prints a pass and an over-full one prints a permanent refusal.
- State the inclusion rule IN the document, next to the members, so the next writer does not
  "tidy" a plain-text name into the matched form. Name the verification command there too.
- A member that is a QUESTION for the owner, rather than work the gate judges, correctly has no
  criterion — so it must be named in a form the census cannot see.

The general shape is [[enumerate-the-transforms-between-authoring-and-use]] with the document as
the transform: the artifact that ACTS is the census derived from your text, not the text you meant
to write. Related: [[a-gate-grepping-a-literal-forbids-naming-it-once]],
[[a-guard-must-be-satisfiable-not-just-failable]], [[a-briefs-lane-list-cannot-include-its-authors-own-lane]].
