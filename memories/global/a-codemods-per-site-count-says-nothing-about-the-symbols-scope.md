---
name: a-codemods-per-site-count-says-nothing-about-the-symbols-scope
description: A sweep injecting a reference to a shared helper reports a complete per-site count while the helper resolves in only one of the files it edited.
metadata:
  type: feedback
scope: global
---

A call-site sweep that inserts a reference to a shared helper has TWO obligations, and the count only measures the first: the insertion at each site, and the helper RESOLVING in each file.
A bracket-aware codemod reported `14 of 14`, `1 of 1` and `1 of 1` call sites edited across three files — a census that reads as complete — while the constant it injected was declared in only one of them, so the other two reddened at run time with `<NAME> is not defined` inside an unrelated test's setup, accusing the feature the setup was about.

**Why:** the per-site count is a property of the EDIT; whether the name binds is a property of the FILE, and nothing in the sweep's own output is about it. The failure surfaces as a `ReferenceError` at the first use, which in a test file is usually a precondition block for some other subject, so the red names the wrong party.

**How to apply:** make the sweep's census TWO numbers — sites edited and files whose declaration was ensured — and have the script refuse when a file it edited neither declares nor imports the symbol. Prefer a symbol the file already has (an existing fixture, an import) over a new shared module when the injected value is trivial and the consumer validates it anyway; where each file owns a copy, say in a comment why the copies cannot disagree. Then `node --check` (or the equivalent parse) and the suite, because a parse is blind to an unresolved name at module scope.

Related: [[a-codemod-matching-a-callee-name-edits-the-wrong-binding]] · [[replacing-a-list-with-a-glob-changes-the-set]] · [[a-name-resolved-at-runtime-fails-silently]]
