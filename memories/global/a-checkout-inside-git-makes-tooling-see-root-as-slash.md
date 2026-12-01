---
name: a-checkout-inside-git-makes-tooling-see-root-as-slash
description: "A scratch checkout placed INSIDE .git passes every test git applies to it while build tooling walks up, meets the git directory and computes the project root as / — so relative config paths resolve from the filesystem root and the suite reports many failed FILES with zero failing assertions"
metadata:
  type: feedback
scope: global
---

Put a temporary or scratch checkout **beside** the repository, never under its git directory.

A checkout at `$(git rev-parse --git-common-dir)/something` is a perfectly good working tree by every test git itself applies: `git worktree add` creates it, `git status` works in it, the files are all there.
The tools that run inside it disagree.
Vite — and anything else that walks up from a config file looking for a project root, stopping at a directory that contains `.git` — meets the git directory on the way up and computes the root as `/`.
A relative path in the config then resolves from the filesystem root, so a `setupFiles` entry of `./test-support/jsdomScroll.ts` becomes `/test-support/jsdomScroll.ts`.

**Recognise it by the shape of the failure, which does not look like a path problem at all.**
One unresolvable setup file fails every test file that would have loaded it, so the run reports a large number of failed FILES with every assertion that did run passing and NOT ONE failing.
Measured 2026-11-02 in `your-project`: 117 failed files, 3301 assertions passed, zero failed, on `Error: Cannot find module '/test-support/jsdomScroll.ts'`.
That reads exactly like a broken branch, and it is a broken location.
Whenever an automated gate reports a red that no developer's own checkout reproduces, suspect WHERE the gate checked out before suspecting the diff.

**Prove it with three checkouts of ONE commit and one command**, which is cheap and decisive: the same commit inside `.git` errored and ran no tests, while beside the repository and in the ordinary working checkout it passed 8 of 8.
Do not reach for an absolute path in the config as the fix — making the entry `resolve(__dirname, …)` changes nothing, because where the root is computed as `/`, `__dirname` is `/` too, and both forms produce the same wrong path.
Anchor the scratch to the MAIN checkout (`dirname` of the shared git directory) rather than to whichever worktree invoked the script, and make the script PRINT the path it used so a test can assert the location instead of recomputing the formula and agreeing with a wrong answer.

Related: [[a-tracked-store-resolves-only-on-its-branch]] is the other half of "where a thing lives decides whether it works".
