---
name: a-mutants-rewrite-rule-can-prefix-match-its-own-subject
description: mutate.py's --rewrite is a plain substring replacement, so a sibling module whose name PREFIXES the subject's silently repoints the copied test at the real unmutated source — the mutant arms where nothing reads and every SURVIVED is unproven
scope: global
metadata:
  type: feedback
---

`mutate.py --rewrite FROM=TO` is `text.replace(FROM, TO)`, applied in order, with no token
boundary. So a rewrite for a SIBLING whose specifier is a PREFIX of the subject's rewrites the
subject's own import too, and the copied test then imports the real, unmutated source from the
parent directory. The mutant arms in a file nothing loads.

Every mechanical signal reads correct while this happens: `grep` finds the mutated line in the
copy, the tracked-file hash is unchanged, the `-t` filter runs the right test, and the run exits 0
as `SURVIVED`. It is indistinguishable from a weak test, and it costs a whole diagnosis — three
hypotheses about SQL row order, an instrumented test and a rewritten fixture — before anyone looks
at the copied test's import line.

**Measured 2026-11-16.** `--rewrite './appraiserComparison=../appraiserComparison'` also rewrote
`./appraiserComparisonData`, the subject. An ordering mutant survived by hand, through mutate.py
scoped and unscoped, and against a fixture built specifically to kill it. With every pattern
terminated by the closing quote (`"./appraiserComparison'=../appraiserComparison'"`) it died
immediately, 1/1 matched expectation.

**The rules.**
- Terminate every `--rewrite` and `--src-rewrite` pattern with the closing quote.
- A KILL is self-proving; a SURVIVED is not. Before believing one, read the copied test's import of
  its subject and confirm it is still relative (`./<subject>`, not `../<subject>`).
- Once the test reads the COPY, the copy's own sibling imports must resolve too, which is what
  `--src-rewrite` is for. Needing it is the sign the test is finally reading the mutant.
- A stored `mutgroup-*.json` rewrite spec goes stale: a test importing its subject RELATIVELY needs
  no subject rewrite at all, and an `@/`-style one refuses with `rewrite source not found`.

This is [[a-mutant-must-arm-where-the-consumer-reads]] at the harness's own seam rather than at a
generated-file seam, so the same posture applies: name the artifact the consumer loads, and prove
the mutant arms THERE.
