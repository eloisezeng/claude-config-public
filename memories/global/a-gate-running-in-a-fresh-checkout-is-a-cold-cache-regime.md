---
name: a-gate-running-in-a-fresh-checkout-is-a-cold-cache-regime
description: A merge gate that runs the suite in a scratch checkout tests a cold-build regime your in-place re-run cannot reproduce, so attribute its red by running the suite cold at BOTH your head and the base before suspecting your branch or the gate
metadata:
  type: feedback
  scope: global
---

A gate that copies the commit into a scratch checkout and runs the suite there is not running the
suite you ran.
Your working tree has a warm build cache; the scratch checkout compiles every route, page and module
for the first time, inside the same window the tests are timing.
Every assertion with a deadline — a recorder that must go live within 30 s, a drag preview that must
carry a transform within 20 s, any surface the product produces during an interaction — is measured
against a first compile that your own run already paid for and threw away.

**Re-running in place cannot ask the question.**
It is green because the cache is warm, which proves nothing about the regime that refused you.
Reproduce the regime instead: delete the build cache (`rm -rf .next-e2e-*` and its equivalents) and
run the full suite cold at your head AND at the base, alternating.

Read the result as attribution, not as a verdict on the test:

- Cold red at the base too — including on a DIFFERENT spec — exonerates your branch, and the
  rotating subject is the signal, not noise: the regime fails whichever deadline is tightest that
  run, so a per-spec hunt chases the wrong object.
- Cold green at the base while your head reds cold implicates the diff, and then the suspects are
  whatever your change made slower or re-ordered, not the spec that named itself.

Measured 2026-11-20 in one hour on one machine, same 359-test Playwright suite: the branch red twice
through `scripts/merge.sh` (335 s, 337 s, both on `todo25-lanes-sync.spec.ts:44`), green in place
(224 s), the base green in place (222 s), and the base **red cold** (270 s) on
`label-lanes.spec.ts:164` — a different spec in the same family. The third gate attempt then passed
and merged, so the cold red rate was about two in three rather than certain.

Two corollaries follow.
A hand-named warm-up inside one spec (that spec compiling the two routes it knows it needs) fixes
that spec and leaves every sibling exposed, so the cure is a pre-compile derived from the
application's own route directory with its completeness asserted.
A red in this class is also not licence to bypass the gate: record each attempt and its failing
spec, attribute it by the cold comparison above, and let the gate merge when it passes.

Related: [[an-intermittent-failure-is-a-rate-not-an-environment]] measures a rate once the regime is
known; this memory is about finding the regime, which a rate taken in the wrong one cannot do.
[[a-ci-only-slowness-needs-the-codes-contribution-bounded-first]] bounds what the code could
contribute once attribution points at the diff.
