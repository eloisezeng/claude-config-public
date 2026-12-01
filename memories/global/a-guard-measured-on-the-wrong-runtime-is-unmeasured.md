---
name: a-guard-measured-on-the-wrong-runtime-is-unmeasured
description: A language feature measured on the dev machine's runtime says nothing about CI's pinned one, and the gap reads as a green suite
metadata:
  type: feedback
scope: global
---

A fix that depends on a LANGUAGE OR RUNTIME FEATURE is unverified until it runs on the version
the CONSUMER pins, and the local suite cannot see the gap: every assertion passes on the
runtime you are standing in, so the measurement reads green and the regression appears only
after the merge, in a job you did not run.

Read the pinned version out of the workflow (`grep -rn 'node-version\|python-version\|toolchain'
.github/workflows/`) BEFORE claiming a run is green, then fetch that exact runtime and re-run.
A tarball costs a minute: `https://nodejs.org/dist/v20.19.0/node-v20.19.0-<platform>.tar.gz`,
extracted anywhere, run as `PATH=<dir>/bin:$PATH <the suite's own command>`. Note which
workflows pin NOTHING — those take the runner's default, which is a third version again.

The costly shape is a feature whose absence is FALSY rather than an error. `import.meta.main`
is `undefined` on Node 20 and `true` on Node 24, so `if (import.meta.main)` silently takes the
other branch instead of throwing: the program exits 0 having done nothing. Measured: an entry
guard rewritten to `import.meta.main` stopped the tool running at all under CI, and reddened
the very positive control its own commit had added, while the local suite stayed green at 43
passing. Prefer a feature whose absence THROWS, or test for it explicitly
(`typeof x === "boolean"`) so the fallback is chosen rather than fallen into.

Where you must support both, export WHICH test was used
(`export const RUNTIME_HAS_IMPORT_META_MAIN = typeof import.meta.main === "boolean"`) and let
the check assert the matching branch — the strong property where the runtime offers it, and the
measured GAP asserted BY NAME where it does not. Asserting the strong case unconditionally reds
CI; asserting it only on the newer runtime lets a green log imply a guarantee that does not hold
where the suite really runs, which is the worse of the two. File the version bump as its own
lane and warn there that removing the fallback BEFORE raising the pin silently breaks every
machine still on the old one.

Same family as [[verify-in-the-consumers-condition]], on the version axis rather than the
cwd/env one, and the reason [[a-subset-run-is-not-a-suite-run]] is not sufficient on its own:
a full suite on the wrong runtime is still the wrong measurement.
