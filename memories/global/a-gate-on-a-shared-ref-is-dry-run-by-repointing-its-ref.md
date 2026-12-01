---
name: a-gate-on-a-shared-ref-is-dry-run-by-repointing-its-ref
description: A completion gate whose subject is a shared ref first runs after the irreversible step, where a broken clause is indistinguishable from unfinished work, so parameterize its ref and evaluate it at your own head beforehand
metadata:
  type: feedback
scope: global
---

A done-check, landing gate or close-time check written against `origin/main` has exactly ONE
natural moment to run: after the merge. That is the worst moment to discover a broken clause,
because a refusal then reads as "the work is not finished" and the cheap repairs — rewording a
comment, adding a file — are already behind a pushed merge commit.

PARAMETERIZE THE SUBJECT REF (`REF="${REF:-origin/main}"`) and evaluate every clause at your own
branch head before you merge. The gate's own inverted CONTROL mode is usually the cheapest way in:
point its control ref at your head and read `DONE_CHECK_FAILED_CLAUSES=0` — the control then
reports FAILED, which is the good answer, because it is saying the clauses passed on a tree it
expected to refuse. Pin the control to a literal pre-change SHA at the same time, since a control
reading `origin/main` goes vacuous the instant your merge lands and can never be re-run.

**Why this is not the same as running the gate the turn you inherit it.** Running it early tells
you the gate refuses TODAY, which is correct and expected while the work is undone; it cannot tell
you whether it will ACCEPT the finished work. Only evaluating it at your own head answers that,
and that is the half a gate declared as a command never has measured.

Measured 2026-11-30 on `your-org/your-extension-project`: `CONTROL=1 CONTROL_REF=<branch head>` reported
`DONE_CHECK_FAILED_CLAUSES=0` before the merge, and `CONTROL=1` at the pre-change SHA refused six
clauses while printing the real declarations it found. Two of the twelve clauses had to be
rewritten first — see [[a-gate-grepping-a-literal-forbids-naming-it-once]] for what was wrong with
them — and both repairs were made before the merge rather than under it.
