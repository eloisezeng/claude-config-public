---
name: a-suite-that-imports-what-production-concatenates-cannot-see-the-shared-scope
description: Where production loads many files into ONE shared scope, a suite that imports each file separately tests a different loader and is blind by construction to every collision between them
metadata:
  type: feedback
scope: global
---

A module loader gives every file its own scope.
Where production instead loads the same files into ONE shared scope, a suite that `require`s or
`import`s them is not testing a weaker version of production: it is testing a DIFFERENT LOADER,
and every defect that lives in the sharing is invisible by construction rather than by
oversight.
No assertion is missing, no file is untested, and the coverage report is full.

Measured in a Chrome extension.
`chrome.scripting.executeScript({ files })` loads every named file into one JavaScript world per
DOCUMENT, and a script-level `const`, `let` or `class` belongs to that world's shared global
lexical scope.
Thirteen of fifteen injected files declared a top-level name an earlier file had already
declared -- `API` in eleven of them -- so the FIRST click threw
`SyntaxError: Identifier 'API' has already been declared` at the second file, and the feature
had never run in a browser at all while 245 tests passed.
A review panel reported the symptom as a double-injection risk on the SECOND click, which
understated it by one click: the set could not run once.

The class is wider than extensions.
Ask it of classic script tags, a concatenating bundler, `importScripts`, `source`d shell
fragments, a SQL script run as one batch, and any plugin host that evaluates files into one
interpreter.
The remedy is to build a test world that loads the files the way the CONSUMER loads them -- for
JavaScript, one `vm` context and the real file list read from the producer's own source, never a
list restated in the test -- and to assert what leaks into it, so a new top-level name is a
failing test rather than a user's problem.
Note that `var` and `function` redeclaration do NOT throw, so a file-by-file audit for "does
this collide?" answers wrongly: only evaluating the real set in one scope answers.

Related: [[a-hand-written-stub-more-permissive-than-the-real-api-hides-a-class]] ·
[[verify-in-the-consumers-condition]] · [[a-mutant-must-arm-where-the-consumer-reads]]
