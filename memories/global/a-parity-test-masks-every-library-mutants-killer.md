---
name: a-parity-test-masks-every-library-mutants-killer
description: Where a repo asserts a generated artifact matches its sources, that one test reddens for EVERY mutant in the sources, so the whole-suite run reports a structural kill and names no assertion
metadata:
  type: feedback
scope: global
---

A repository that ships a generated artifact beside its sources usually guards the pair with one
test: the committed bundle is byte-identical to what the modules assemble to.
That test is sound, and it quietly makes the whole suite useless as a mutation instrument.

Arm a mutant anywhere under the sources and run the whole gate, and the gate goes red because the
PARITY test failed -- the mutated source no longer assembles to the committed bundle.
The run therefore reports a kill for every mutant you will ever arm, including the mutants your
tests cannot see, and the one thing a mutation battery exists to tell you is which ASSERTION
noticed.
Measured: five mutants in one `lib/store.js` all reported
`the committed userscript is byte-identical to what the modules assemble to` and nothing else,
and two of the five turned out to SURVIVE the assertions they were written against once the
parity test was out of the way.

So run a source mutant against ONE test file, never the whole gate, and attribute the kill to the
named test it reddens.
A mutation driver should take the gate as a parameter for exactly this reason -- a `--gate file
--test test/x.test.js` mode beside the whole-suite mode -- and the driver's whole-suite mode is
then only honest for a mutant armed in the GENERATED artifact, where parity still holds.

The same shape appears wherever one cheap structural guard quantifies over the files a mutant must
live in: a lockfile-in-sync check, a golden-snapshot check, a formatter check, a "generated types
match the schema" check.
Ask which guard your mutant trips BEFORE it reaches the test under study, and take that guard out
of the run rather than reading its red as an answer.
