---
name: a-codemod-matching-a-callee-name-edits-the-wrong-binding
description: A codemod keyed on a callee NAME edits test-local wrappers that shadow the import, and an injected default must sit where a spread can override it
metadata:
  type: feedback
scope: global
---

A codemod that injects a missing argument at many call sites is keyed on a callee NAME, and a name
is not a binding. Resolve shadowing FIRST: collect the file's own `const <name> = …` / `function
<name>` declarations and skip those callees, because a test file's local
`const makeAcquirer = (opts) => makeAcquirerReal({ providerFor: availableEverywhere, ...opts })`
already supplies the value, and injecting at its call sites OVERRIDES a working fixture with the
fake (measured: 20 acquirer tests turned red, every stack starting at the fake's own throw, which
reads as a product defect and is a rewrite defect).

POSITION IS SEMANTIC, and the right end differs by how the site was found. Where the COMPILER named
the site, append LAST: the compiler has already said no spread in that literal supplies the value,
which is exactly what licenses writing past a spread. Where the site came from anywhere else — a
cast the compiler cannot see through, a grep, a hand list — PREPEND, so the injection is a DEFAULT
any spread can override; `{ history, ...deps, providerFor: fake }` silently overrode the provider
four tests passed through their own `deps` (4 failed of 2,776).

**Why:** both halves fail by overriding a correct value with a plausible one, so the result compiles,
typechecks and reads as a true finding about the code under test. The oracle that found a site also
decides where the edit may go.

**How to apply:** take the census from the compiler and edit only sites it names; skip shadowed
callees; append at compiler-named sites and prepend everywhere else; insert AFTER an existing
trailing comma; never write a fresh property onto an ANNOTATED literal whose type lacks it (the
excess-property check refuses it — spread at the call instead); and read every post-rewrite failure
as a claim about the FIXTURE before a claim about the product. Related:
[[encode-the-invariant-in-the-shape-not-another-guard]] ·
[[a-fixture-helpers-default-pins-the-swept-axis]]
