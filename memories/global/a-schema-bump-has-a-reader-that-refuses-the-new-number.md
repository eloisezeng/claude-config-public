---
name: a-schema-bump-has-a-reader-that-refuses-the-new-number
description: Bumping a generated artifact's schema version breaks the consumer that declares the version it understands and refuses any other, and a consumer projecting its answer field by field forwards none of the new fields either
metadata:
  type: feedback
scope: global
---

A spec that says "`SCHEMA` goes 1 → 2" names ONE of the two halves.
The other half is the consumer, which declares the version IT understands and REFUSES an artifact carrying any other number — that refusal is usually the best-documented line in the file, written precisely so a half-deploy cannot answer out of a shape whose fields may have moved.
Bumping the writer alone therefore does not produce a mismatch warning: it produces a consumer that refuses every request, and it does so at the next deploy rather than in any test that reads the artifact directly.

**Why:** the version constant is the one value whose whole purpose is to be compared ACROSS files, so it is the one value a single-file diff cannot judge. Measured 2026-11-30 on your-university_scheduler: `scripts/gen_mcp_assets.mjs`'s `SCHEMA` 1 → 2 against `worker/mcp.js`'s `const INDEX_SCHEMA = 1`, whose `readIndex` returns `ok: false` for anything else. A mutant leaving the worker at 1 reddened 31 assertions — every tool call, not one — which is what the live server would have done.

**How to apply:** grep the version constant's SPELLING across the whole tree before bumping it (`INDEX_SCHEMA`, `SCHEMA`, `*_VERSION`), move every half in ONE commit, and arm a mutant that leaves the reader behind — a suite whose fixture is the real regenerated artifact kills it loudly.
Then ask the second question the same change raises: a consumer that PROJECTS its answer field by field (`{ code: d.code, terms: d.terms, … }`) forwards a newly added field to nobody, so "the asset carries it" and "a caller receives it" are two facts. Name each projection site and assert the field at the SURFACE the caller reads, not in the asset. A field passed through as a whole sub-object (`terms: d.terms`) does carry its own new members; a sibling field added beside it does not.
Related: [[moving-an-answer-to-a-new-field-leaves-the-old-guards-reading-unanswered]], [[one-fact-on-two-routes-is-dropped-by-the-second-envelope]].
