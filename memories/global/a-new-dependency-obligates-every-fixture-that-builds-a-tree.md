---
name: a-new-dependency-obligates-every-fixture-that-builds-a-tree
description: Moving a value's home adds a file every scratch-tree fixture must copy, and no compiler, type or diff names those fixtures — so the full suite is where it surfaces
metadata:
  type: feedback
scope: global
---

Moving a value out of one artifact and into another changes **what a scratch tree must contain**, and
nothing enumerates the fixtures that build such trees by hand-typed list. A fixture that copies
`["a.json", "b.json", "c.js", "d.js"]` into a temporary directory and runs a generator over it keeps
compiling, keeps type-checking, and shows no diff line when a FIFTH file becomes required. The
generator then refuses correctly, the test dies, and the cause reads as a defect in the generator.

**Why:** measured 2026-11-30 on `your-university_scheduler`. Term provenance moved out of a `node:vm`
evaluation of `public/data.js` and into a strict-JSON sidecar `public/schedule-sources.json`. One
fixture, `agents/test_mcp_assets.mjs`, copies four named `public/` files into a scratch tree. The
sidecar was not among them, so the tree could not date a term and the generator refused:
`refusing to generate: public/schedule-sources.json`, then a cascade `ENOENT`. The process DIED, so
56 of that file's 107 assertions ran, 2 failed, and **51 never ran at all** — a red whose assertion
count is itself wrong. No seat re-ran that check after the move, so the four-leg gate at the arc's
last commit is where it surfaced, which is exactly the case the full-suite rule exists for. The
fixture's own comment had already recorded this rule TWICE, for two earlier arrivals, and the third
still broke it.

**How to apply:** when you move where a value lives, (1) grep for fixtures that build a tree by a
hand-typed file list and add the new file in the SAME commit as the move; (2) name the file through
the reader's own exported constant (`SCHEDULE_SOURCES_FILE`) rather than a fresh string literal, so a
later rename moves the fixture with it; (3) re-run every check that builds such a tree before you call
the move done; (4) sweep for siblings and record the sweep — on that repo exactly one fixture in
`agents/` had the shape, and the two Python fixtures with a similar list WRITE the artifact rather
than reading it, so they were not instances. A green subset run cannot see this class: see
[[a-subset-run-is-not-a-suite-run]]. The red's own numbers lie about its size: see
[[a-red-suite-with-no-failing-test-lost-a-worker]].
