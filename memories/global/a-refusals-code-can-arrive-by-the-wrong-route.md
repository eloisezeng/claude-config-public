---
name: a-refusals-code-can-arrive-by-the-wrong-route
description: A refusal table checking only the error CODE passes when the specific refusal is deleted, because a later generic check answers the same code for a different reason — require each row's MESSAGE to name its own mechanism, or a mutant removing the guard reads as green
scope: global
metadata:
  type: feedback
---

A protocol or validator with a small set of error codes reuses each code across many causes.
A test table of `(input, expected code)` rows therefore cannot tell *which guard* produced the answer — only that something did.
**Delete a specific refusal and the input usually falls through to a generic one that answers the same code**, so the mutant survives and the row looks like coverage.

Measured on a JSON-RPC endpoint, two of twenty-seven mutants survived this way:

- Removing the "batching was removed from the spec" refusal still answered `-32600`, because a JSON array **is** an object, so it fell through to the `jsonrpc !== "2.0"` check and `[].jsonrpc` is `undefined`.
- Removing the unknown-tool refusal still answered `-32602`, because the call then fell into the course-lookup path and was refused for a missing required argument.

Both inputs got the right code for entirely the wrong reason, and a table checking codes alone reported both as passing.

**Require every row to name the mechanism.**
Add a message fragment per row — a regular expression over the error's own text — chosen to be something only the intended guard would say: `/batch/i`, the offending tool's name, the missing field's name.
That is cheap, it reads as documentation of which guard owns which input, and it kills the whole class at once.

Two cautions.
A fragment matching a word the generic refusal also uses buys nothing, so pick the one phrase the specific guard is alone in saying.
And when a message is user-facing text rather than a wire value, the test is now coupled to copy: say so in the file, so a later reword is corrected in the test rather than the assertion being deleted as brittle.
