---
name: a-property-copying-wrapper-turns-a-settable-field-into-a-snapshot
description: Any helper that COPIES properties — Object.assign, a spread clone, a JSON round trip — reads each accessor once and writes the RESULT as a plain value, so a field documented as settable silently becomes a read-only snapshot and every test written the documented way passes while measuring the initial value; declare the accessor in the OUTER literal (or defineProperties), pin it with an outcome row, and guard the class structurally
scope: global
metadata:
  type: feedback
---

A fake, a wrapper, or a decorated object is routinely assembled by copying properties onto a base: `Object.assign(base, { …, get x() {…}, set x(v) {…} })`, `{ ...source }`, `structuredClone`, a JSON round trip.
**Every one of those reads an accessor ONCE and writes its RESULT as a plain data property. The getter is invoked at construction, its value is frozen in place, and the setter is not copied at all.**

The field therefore still exists, still type-checks, and still reads — it reads the value it had when the object was built, for ever.
A caller that writes it replaces a dead value on its own handle and reaches nothing.
This is invisible one site at a time: the compiler sees a property of the right type, the docblock says the field is settable, and a test that sets it and then asserts against the state it expected passes as long as the assertion does not depend on the write.

Measured 2026-11-30 in `extension/test/support/fakes.ts` (your-extension-project): `fakeTabs()` returned `Object.assign(bridge, { …, get live(), set live() })` while its own docblock said "A test that moves the page assigns it". `h.tabs.live = markAt(2)` was silently ignored and `tabs.mark` answered `markAt(0)` for the whole test. Ten existing tests already assigned it, and a mutant removing all ten left 69 of 69 rows green — so no test had ever been measuring what its comment claimed.

**The repair is structural, not a guard.** Declare the accessor pair in the OUTER object literal (`return { ...base, get x() {…}, set x(v) {…} }`) or use `Object.defineProperties` with `getOwnPropertyDescriptors`.
Spreading the base into the literal is safe: what breaks the accessor is being *read from a source*, not being written into a target.

**What to pin.** Owe an OUTCOME row — write the field, then read it back through the method a consumer actually calls — because a structural row alone passes for a descriptor that is an accessor over the wrong variable. Add the structural row beside it so a future flattening NAMES the property rather than only reddening the outcome. Then guard the CLASS with the project's own parser, not a grep: no `Object.assign` argument anywhere in the support tree may carry a get/set accessor, failing closed when the walk finds no files. See `[[a-mutant-killed-only-by-a-structural-assertion-is-a-live-defect]]` for why the outcome row is the one that matters, and `[[a-guard-that-re-reads-source-as-code-is-lexing]]` for why the class guard parses.

**The docblock is the tell.** Prose saying a field is settable, beside a construction that copies properties, is this defect; the sentence is the only thing in the file that states the intent, and nothing checks it.
