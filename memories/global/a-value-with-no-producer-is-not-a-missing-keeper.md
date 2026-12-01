---
name: a-value-with-no-producer-is-not-a-missing-keeper
description: A page value with no keeper splits into ones a row can already answer and ones whose PRODUCER or INBOUND FIELD does not exist; measure that split before writing a column
metadata:
  type: feedback
scope: global
---

A finding of the form "these N values the page states are kept nowhere" reads as one piece of
work — N columns and N writers — and it is usually two or three different pieces. Before writing
any column, ask of each value separately: does a row this store already holds answer it, is there
a STEP that produces it, and is there a FIELD it can arrive in? A column whose writer does not
exist is the same defect as the invented number it replaced, one layer down, and it reads green
in every test because the test supplies the value.

Measured 2026-11-30 on your-extension-project's R-439 "Developer details" page, handed over as "four writers, a
migration and a publish-path change": two of the four were answerable from rows already written
by production paths (fork origins recorded in each stored document, repairs recorded beside the
report that asked for one), and two could not be written at all — one had no producer anywhere in
the servers, only a sample-SIZE setting and a rule answering whether to run, and the other had no
property in the document format, so the publish path had nothing to write and the servers could
not invent it. The real change added NO migration, which also dissolved a coupling the dispatch
had assumed between two items.

**Why:** the split is only visible before the code is written; afterwards the column exists and
the absent producer is invisible to the compiler, to coverage and to a reviewer reading the diff.

**How to apply:** per value, name the row or the step that answers it and paste the search that
found nothing. Land the answerable ones as counted reads, keeping them in a type DISTINCT from
the unanswerable ones when the two carry opposite obligations (a counted number must not be
marked as example data; an invented one must be), so the compiler names every call site on the
day a value moves. File each unanswerable value as its own lane naming its missing producer or
missing field, and say which of the two it is. See [[measure-a-lanes-inlet-not-its-enable-flag]]
and [[answer-five-written-questions-before-implementing]].
