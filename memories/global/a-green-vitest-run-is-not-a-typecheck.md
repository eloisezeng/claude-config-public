---
name: a-green-vitest-run-is-not-a-typecheck
description: "vitest/jest transpile each file and STRIP types without checking them, so a test importing a type from a module that does not export it runs green and commits clean; run tsc --noEmit before every commit, not once per session"
metadata:
  node_type: memory
  scope: global
  type: feedback
  originSessionId: 1dcd0b99-03dd-4b06-9e51-d2d173498bbf
  modified: 2026-11-19T20:16:34.687Z
---

A test runner that transpiles (vitest, jest with esbuild or SWC) **erases** type syntax
without checking it. A `import type { X } from "@/lib/wrong-module"` therefore compiles to
nothing at all, the suite never touches it, and the file reads **green** at any number of
passing cases.

**Measured 2026-11-19** in the your-project repository: `SettingsPanel.count-one-on-beat.test.tsx`
imported `CorrectionAction` from `@/lib/types`, which does not export it (it lives in
`@/lib/playerReducer`). The suite read **4 passed**, the commit went in, and `npx tsc
--noEmit` then named it — `error TS2305: Module '"@/lib/types"' has no exported member
'CorrectionAction'` — one task later, in a commit about something else.

**The rule: run the typecheck before EVERY commit, not once per session.** A session-level
typecheck answers for the tree at the moment it ran and for nothing committed afterwards, and
the gap is invisible precisely because the suite is green. A commit that needs a later commit
to fix its own types also makes a bisect lie about which change broke the build.

**The sharpest form of the class**: a TYPE-ONLY import is the one construct whose
wrongness has no runtime consequence whatever. Every other mistake in a test file shows up
as a failing case. This one shows up only in the compiler, so the compiler has to be in the
per-commit loop rather than the per-arc one.

shape one level out — a check whose INPUT is not yet built reads green over a broken branch.
[[verify-claims-against-artifacts]] is the general rule this is an instance of: the artifact
that decides "does this typecheck?" is the compiler's output, never the suite's colour.
