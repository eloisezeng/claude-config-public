---
name: a-scripts-entry-guard-is-symlink-sensitive
description: The usual `import.meta.url === file://${process.argv[1]}` entry guard is FALSE whenever a symlink is in the invoked path, so the script exits 0 having done nothing — indistinguishable from a clean run, and it makes every outcome assertion vacuous
metadata:
  type: feedback
---

`import.meta.url` is always a fully resolved real path; `process.argv[1]` is the path as invoked.
The two differ whenever a symlink sits anywhere in that path, so the idiomatic guard
`if (import.meta.url === \`file://${process.argv[1]}\`) main()` silently declines to run.
Compare REAL paths instead: `realpathSync(process.argv[1]) === fileURLToPath(import.meta.url)`, inside a try/catch.

**Why:** the failure is invisible. The script exits 0 with no output, which is exactly what a clean run looks like, and every assertion of the form "it exited 0" or "it did not act" passes.
Measured 2026-11-16: four hooks in `~/dotfiles/claude` carried the fragile form. A scratch-tree test of one of them resolved through macOS's `/var` -> `/private/var` link, so the copy never ran and the test reported in-budget content as allowed while measuring nothing.
Worse, a 66-assertion suite for another one went fully green while that hook was disabled outright by an unresolved import, because its cases all asserted an exit code and an absence of action.
The same shape bites in production wherever a hook is wired through a symlinked directory, and `~/.claude/hooks/` is a symlink farm.

**How to apply:** compare real paths, and pin the guard with an assertion that the script PRODUCED something — its report, its refusal, a named side effect — never that it exited 0.
An exit code alone cannot distinguish "ran and found nothing" from "never ran".
The same realpath care applies to any path EQUALITY a script makes about its own files: a gate keyed on `resolve(path)` misses the symlink an author actually edits.

Related: [[a-mention-is-not-a-property]] · [[absence-needs-a-probe-that-could-see-presence]] · [[a-mutant-must-arm-where-the-consumer-reads]]
