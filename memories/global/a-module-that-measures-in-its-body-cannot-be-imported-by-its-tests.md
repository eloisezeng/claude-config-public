---
name: a-module-that-measures-in-its-body-cannot-be-imported-by-its-tests
description: A script whose module BODY measures and calls process.exit kills the test process during its own import, and the runner then reports the file as passed over rows that never ran — a file-level green covering zero assertions
scope: global
metadata:
  type: feedback
---

A command-line guard or tool written as a top-level script measures the world in its module body and exits with its verdict. That shape is fine until something imports it, and the thing that most wants to import it is its own test file.

**An `import` of such a module runs the measurement, prints the report and calls `process.exit` before the first test registers.** With `node --test`, the runner then reports that file as `tests 1, pass 1` — one passing FILE and not one passing assertion. Measured 2026-12-01: a test file holding eight rows against the real checkout reported `pass 1` and ran none of them, and the summary looked quieter rather than weaker, which is the same tell as [[a-mutant-whose-effect-is-a-skip-survives-every-row]].

The fix is to put the whole command-line path behind the entry-point guard — a `cli(argv)` function called only when the module is the program — so importing it runs nothing. Write that guard carefully: [[an-entry-point-guard-must-compare-resolved-paths]].

Then pin the property, because nothing else will. A row that spawns `node -e 'import(url).then(m => console.log("IMPORTED", typeof m.judge))'` and asserts stdout is **exactly** `IMPORTED function` fails on any output the import produced and on any exit it forced. Asserting only the exit code is not enough: a module that measures and happens to pass exits 0.

The general rule is that a per-file pass count is not an assertion count. Whenever a test file's reported total is suspiciously small — one, or the number of files rather than the number of rows — read it as a claim about the HARNESS and find what ended the process early.
