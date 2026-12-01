---
name: an-ambient-reader-is-not-covered-by-an-injected-value
description: a test that hands a value to one consumer as a literal proves nothing about a sibling that reads the same value ambiently, and it reads as if it covered both
metadata:
  type: feedback
scope: global
---

When one module reads a value from an AMBIENT source (`process.env`, a global, a module singleton,
a clock) while a sibling takes the same value as a PARAMETER, a test that hands the value to the
parameter proves nothing about the ambient reader — and the test reads as if it covered both,
because the name of the thing under test appears in it.

**Why:** the injected half is the half a test author can see. The ambient half has no call site in
the test, so there is nothing to look at and nothing to be missing. The test is not weak, it is
about a different subject, and no amount of reading it reveals that.

**How to apply:** for any security or mode decision, name the SOURCE each reader resolves it from
before writing the row, and set the value in that exact source. Then prove the row arms by mutating
the ambient reader itself, because a mutant at the injected site dies in a test that was always
going to pass.

Measured on your-web-app: `deploymentMode(process.env)` selects production origin enforcement, and the
only production-like `main()` test handed the machine id to `readBuildIdentity` as a literal object.
That test booted in DEVELOPMENT mode and looked entirely production-like, so three `high` findings
about the deployed server's own origin lock, its polling CORS header and its cookie-key sharing sat
invisible behind a green suite for five review rounds. Setting the one variable in `process.env`
made all three reachable, and all three mutants then died.

Expect the ambient reader's own refusals to come with it: the same variable that selected production
mode also sent the boot to the real cloud API for its role, which hands a third party the verdict —
and keep the two seams distinct rather than widening one to serve both.

Related: `[[a-gate-may-not-read-its-verdict-from-the-gated-party]]`, `[[a-mention-is-not-a-property]]`.
