---
name: an-entry-point-guard-must-compare-resolved-paths
description: An "am I the program being run?" guard comparing a realpath'd module URL against a raw process.argv[1] is false whenever any path component is a symlink, so the program runs NOTHING and exits 0 — on macOS that is every /tmp and /var/folders invocation
scope: global
metadata:
  type: feedback
---

A module that must act when run and stay silent when imported ends in an entry-point guard, and the spelling everybody writes is wrong in one direction only — the direction that switches the program off.

**`import.meta.url === new URL(\`file://${process.argv[1]}\`).href` compares a RESOLVED path against an unresolved one.** Node resolves symlinks when it builds `import.meta.url` and does not when it stores `process.argv[1]`. On macOS `/tmp` and `/var/folders` are symlinks to `/private/...`, so `node /var/folders/.../check.mjs` compares `file:///private/var/folders/...` against `file:///var/folders/...`, reads the guard as false, and the process prints nothing and exits **0**.

The failure has no symptom. There is no error, no empty output to notice, and the exit code is the one that means success — so a scratch-tree harness, a CI step that copies the repo to a temporary path, or a checkout under a symlinked directory silently stops running the program while every caller reads green. Measured 2026-12-01: a test-population guard accepted a repository holding an orphan test file it was written to refuse, because it never judged it, and the same shape sat in the repository's `npm test` runner.

**Resolve both sides, in ONE shared module both programs import, and fall back to the literal comparison rather than to `false`:**

```js
export function isEntryPoint(moduleUrl, entry) {
  if (typeof entry !== "string" || entry === "") return false;
  const self = fileURLToPath(moduleUrl);
  const real = (p) => { try { return realpathSync(p); } catch { return p; } };
  return entry === self || real(entry) === real(self);
}
```

The `catch` returning the path unchanged is load-bearing: a `realpathSync` that throws must not be able to turn a program into a no-op, which is what `catch { return false }` would do.

Prove it with a row that passes a symlinked path explicitly — the pure `(moduleUrl, entry)` signature is what makes that possible without spawning — and with a child-process row that runs the real program from a `mkdtemp` directory. An in-process row can never see this class, because importing the module is the one thing that does not exercise the guard. Related: [[a-mutant-must-arm-where-the-consumer-reads]] · [[absence-needs-a-probe-that-could-see-presence]].
