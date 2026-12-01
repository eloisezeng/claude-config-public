---
name: a-parsing-contract-finding-asks-you-to-evaluate-instead
description: A review finding demanding a parsing contract for a generated artifact is usually asking you to delete the parser and evaluate the artifact instead
metadata:
  type: feedback
scope: global
---

A reviewer who says "your extractor does not define how it treats braces inside strings, escaped
quotes, duplicate assignments, or trailing text" has named a real gap and prescribed the WRONG
remedy: specifying those cases writes down a SECOND rule for "which bytes are the value", free to
disagree with the first one. Ask instead what the real consumer does, and be that.

**Why:** the artifact is usually generated code or data that some runtime already evaluates. The
browser evaluating `public/data.js` answers every one of the reviewer's questions for free — the
last assignment wins, a brace inside a string is a string, an escape is an escape — because they
are not questions about a rule, they are questions about a language. Measured 2026-11-30 on the
your-university Scheduler: `scripts/rebuild_data_js.py` extracted `window.__SCHEDULE_SOURCES__` with a
regex anchored on the FINAL assignment, and the spec proposed a JavaScript brace matcher beside it.
Evaluating the real 2,617,542-byte file in `node:vm` with a stub `window` took **152 ms** and left
the sandbox defining exactly the three globals the browser sees.

**How to apply:** when a finding demands a parsing contract, first ask whether a runtime you
already ship evaluates these bytes. If one does, evaluate them in a sandbox with only the globals
that runtime supplies, bound the evaluation with a timeout, and say in the file that the parsing
rule was dissolved rather than specified. Then keep the VALIDITY rules — being the consumer tells
you what the value is, never whether it is usable — and pin them against the existing validator so
the two languages cannot diverge. This does not license evaluating untrusted input: it applies to a
generated, committed artifact, and the sandbox gets no DOM and no network.

Related: [[a-guard-that-predicts-a-writer-must-be-that-writer-run-dry]] is the same move one level
up, and [[the-product-may-already-own-the-write-path]] is the same instinct about writes.
