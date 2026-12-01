---
name: a-copy-dir-mutation-harness-cannot-arm-a-transitive-consumer
description: a mutation harness that copies src+test into one directory and rewrites the TEST's import arms nothing when the consumer reaches the module through another module, and it reports SURVIVED rather than MISARMED
scope: global
metadata:
  type: feedback
---

A mutation harness that arms by COPYING the source and its test into one directory and rewriting the
TEST copy's import arms the mutant only where the test imports the mutated module DIRECTLY. Where
the test reaches it TRANSITIVELY — through a generator script, a hydrate/state module, any sibling —
the consumer still loads the real path, so the mutant never arms; and because tests DO run, the
harness's no-test-executed guard cannot fire and it prints **SURVIVED**, which reads as a test
finding rather than as the harness failing open. Copying the intermediate module in unmutated does
not rescue it: companions are placed with no import rewrites, so their own sibling imports resolve
into the copy dir and the BASELINE goes red instead.

**Before believing any SURVIVED, name the artifact the consumer loads and confirm the mutated bytes
are on that path.** Where they are not, mutate the real path inside a SCRATCH tree and keep the same
five guarantees: the `old` text occurs exactly once, the baseline is refused unless green, a run that
executes no test is MISARMED and never SURVIVED, the TRACKED file's sha256 is asserted unchanged
before and after, and the verdict comes from the run's own exit status. Control the runner itself
with an absent-site spec (must print MISARMED) and a deliberately broken positive control (must
print KILLED, naming the killers) before reading one real verdict.

The scratch must be a git WORKTREE, not a `git archive` extract, wherever any test shells out to
git: a non-repo scratch gives a red baseline that is the harness and not the product.

A scratch that copies ONE PACKAGE is the same red baseline by a quieter route: a generated module
reaches sibling ROOT directories by relative path, so the copy needs the whole resolution root —
every top-level directory symlinked in, plus `node_modules` for each package and each package's
`package.json` — and the module-not-found it raises instead names a FILE, not the layout, so each
missing one is found serially. Measured 2026-11-30 (your-extension-project, pill facts): four baseline attempts before
green, and the first mutant batch run against the red baseline printed ten identical three-failure
verdicts that said nothing about any mutant.

Measured 2026-11-18 (your-project, count-blocks arc): two of nine mutants were structurally unarmable by the
copy-dir route, and one of them — `mod8` losing its negative-input fold — ALSO exposed that the
expected killer was the wrong test. A clicked-beat golden records which BEATS are clicked, so it is
structurally blind to a defect that moves count NUMBERS; re-aimed at the number tests the same mutant
was killed by nine of them. `[[a-mutant-must-arm-where-the-consumer-reads]]` ·
`[[a-surviving-mutant-may-mean-the-property-is-unobservable]]` · `[[a-control-must-match-the-probes-shape]]`

The MIRROR failure reads as KILLED: a copy that omits a directory the test loads transitively (a
schema dir a shared module imports) fails every file at load with `ERR_MODULE_NOT_FOUND`, so the
mutant "kills" with `pass 0` and no assertion behind it. Read the FAILING TEST NAMES, never the exit
code, and require them to be the assertions you predicted (measured 2026-11-28, your-extension-project sender rule:
`fail 2` on two whole files, then three named tests once `formats/` was copied too).
