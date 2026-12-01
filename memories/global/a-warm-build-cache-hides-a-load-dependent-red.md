---
name: a-warm-build-cache-hides-a-load-dependent-red
description: Reproduce a gate's load-dependent failure in the gate's own BUILD CACHE state — a scratch-checkout gate runs cold, and a warm worktree makes the same suite unreproducible
metadata:
  type: feedback
  scope: global
---

A merge or CI gate that checks out into a FRESH scratch tree has no build cache, so every route,
page and module compiles on demand while the suite's parallel browsers are already hammering the
server. Your own worktree carries that cache from every previous run. Repeating the suite there
reproduces an easier run, and a clean result says almost nothing — the condition you measured is
not the condition that failed.

So when you repeat a suite to turn one red into a rate, make the CACHE part of the condition you
reproduce, alongside concurrency: delete the dist/cache directories before each attempt, and check
whether the cache even moved during your runs (its mtime answers that in one command). State the
cache state beside every count you report.

Measured 2026-11-16 on `your-project`: six WARM full-suite repetitions gave 0 failures and the worktree's
526 MB `web/.next-e2e-3800` never changed mtime; the first COLD repetition failed, 1 in 4, and the
failure named its own cause on the first firing. The defect was real and user-facing — typing lost
before hydration — and the warm runs would have retired it as unreproducible.

Pairs with [[an-intermittent-failure-is-a-rate-not-an-environment]], which fixes the number of
samples; this one fixes what each sample is a sample OF. See also
[[a-ci-only-slowness-needs-the-codes-contribution-bounded-first]].
