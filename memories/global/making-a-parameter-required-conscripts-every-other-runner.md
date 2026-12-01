---
name: making-a-parameter-required-conscripts-every-other-runner
description: Making a value required turns every OTHER process that executes that code into a caller that must supply it — and the one you forget is usually a test harness, a battery or a CI step, not the obvious entry point
metadata:
  type: feedback
scope: global
---

Making a value required is a change to the code's *callers*, and the compiler enumerates only the lexical ones.
Every OTHER process that already executes that code becomes a caller that must supply the value, and those processes have no call site for the compiler to name: a mutation battery that runs the same unit suite in a copy, a CI step, a pre-push hook, a sibling worktree, a script that shells into the same npm script.

**Why:** the obvious entry point is the one you were thinking about when you made the parameter required, so it is the one you fix. The others fail later and accuse the wrong party — or worse, they *succeed* by inheriting the ambient value from whoever launched them, which is the silent sharing the requirement existed to forbid. Measured on your-extension-project's F-54 (2026-11-29): making the end-to-end harness's port band a required `ext_PORT_BASE` was armed with a mutant that gave it a default, and the mutant SURVIVED — because the mutation battery set the variable for its own children, so the absent-base branch was never taken there. The battery runs the extension's unit suite, which binds a real socket, making it a second parallel runner of the very harness being parameterized; it needed a band of its own (`MUTANTS`), read out of the shared table rather than repeated.

**How to apply:** before landing a newly-required parameter, ask "which processes other than the obvious one already execute the code that now demands this?" and answer it by grepping for every invoker of the suite or script, not of the symbol. Give each one its supply explicitly rather than letting it inherit. Where a second runner needs its own value, derive it from the one table (run the module and read the field) instead of writing the number twice. Then check the mutant for the requirement is still OBSERVABLE from the runner that arms it: a harness that supplies the value cannot see a default.

Related: `[[an-ambient-reader-is-not-covered-by-an-injected-value]]`, `[[a-surviving-mutant-may-mean-the-property-is-unobservable]]`, `[[a-new-members-obligations-live-outside-your-diff]]`.
