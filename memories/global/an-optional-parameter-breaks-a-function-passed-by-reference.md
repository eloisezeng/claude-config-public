---
name: an-optional-parameter-breaks-a-function-passed-by-reference
description: Adding an optional parameter to a function is not backward compatible when that function is passed by reference to map/flatMap/forEach, which supply index and array as further arguments
metadata:
  type: feedback
---

Adding an **optional** parameter to a function is backward compatible at every CALL SITE and silently
incompatible at every site that passes the function **by reference**. `Array.prototype.map`,
`flatMap`, `forEach`, `filter`, `find`, `some` and `every` all call their callback with
`(element, index, array)`, so a one-argument function handed to them becomes a three-argument call
the moment it can accept more.

Measured 2026-11-22 in `your-other-project`: `auditModule(rel: string)` gained an optional
`src = readFileSync(join(REPO, rel), 'utf8')` so a test could hand it planted source. Every explicit
call still compiled and read correctly. `const SITES = AUDIT_CORPUS.flatMap(auditModule)` then passed
the array INDEX as `src`, and `ts.createSourceFile` was handed the number `0`:
`TypeError: s.codePointAt is not a function`, **0 tests run** — the whole file failed to collect, so
the failure did not even name the assertion it broke.

**Why:** the compiler cannot flag it. `(rel: string, src?: string) => CallSite[]` is assignable to
the callback parameter type `(value: string, index: number, array: string[]) => U` only when the
second parameter's type rejects `number` — and it does here (`string`), yet TypeScript's
bivariant-ish callback checking let `flatMap(auditModule)` through. A default VALUE also hides the
problem from any reader who greps for `undefined`, because the parameter is never undefined; it is
the index.

**How to apply:** when adding an optional parameter, grep the function's own name WITHOUT a following
`(` — that finds every by-reference use — and wrap each one in an arrow that passes only the
arguments you mean (`flatMap((rel) => auditModule(rel))`). Prefer that arrow even where the current
signature is safe, because it is the site that silently absorbs the next parameter too. Treat a
collection method whose callback is a bare identifier as a latent arity contract, and note the reason
