---
name: new-content-satisfies-an-old-guards-escape-clause
description: Adding a surface to an artifact can satisfy an existing guard's disjunctive escape, retiring it with no diff line in the guard
metadata:
  type: feedback
scope: global
---

A guard written as `<the real property> || <an honest escape>` is retired the moment anything you ADD to the artifact satisfies the escape — and the diff shows no change to the guard at all, so no reviewer, no test and no census names it.

Measured 2026-12-01 on your-universityfood: `check_seo_surface.mjs` asserted `homeDishes.length > 0 || anyUnposted` over the whole home page, where `anyUnposted` is `/class="empty"/`. The escape existed because a hall the dining team have not posted yet is not a defect. Adding a two-week listing below the cards put 14 `class="empty"` lines on every page the Worker will ever render (House Dinner is never served on a Saturday or a Sunday and the listing says so for each), against 0 in the cards. The guard became a tautology. A home page served mid-deploy with 0 dishes in BOTH cards passed it, and the failure surfaced two assertions later as "every dated dish is missing from the home page" — a correct observation phrased as an accusation against two pages that were fine.

**How to apply:** before adding a surface to an artifact that guards already read, grep those guards for a disjunctive escape (`|| anyX`, `or it says plainly`, `unless`, a default bucket) and ask which side of the new content satisfies it. Fix by SCOPING both halves of the guard to the region it is about, through a pure split keyed on the marker the content already owns, never a second copy of the string. Prove the repair with the mutant the live run handed you — the old region emptied, the new one whole — and assert the page-wide rule PASSES on it while the scoped rule FAILS; without that pair the test passes for a split that does nothing. Add a second assertion for what the scoping gives up, so the new surface is not left unguarded.

**Why:** the escape clause is the half nobody re-reads, and the content that satisfies it arrives from a different change than the one that wrote it.

Related: [[an-exclusion-set-must-not-include-the-catch-all]] · [[a-guard-must-be-satisfiable-not-just-failable]] · [[a-missing-check-may-fail-loudly-at-the-wrong-subject]]
