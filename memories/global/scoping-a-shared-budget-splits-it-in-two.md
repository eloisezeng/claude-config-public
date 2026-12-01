---
name: scoping-a-shared-budget-splits-it-in-two
description: Narrowing a counter by a new discriminator is correct for a per-subject cap and a bypass for a resource budget; classify what each cap is ABOUT before adding the conjunct
scope: global
metadata:
  type: reference
---

A table that gains a second kind of row makes every unscoped count over it ambiguous, and the repair is NOT uniform.
Classify each cap by what it is ABOUT before narrowing anything:

- A **per-subject cap** (one mailbox's links, one account's requests) must be SCOPED to its own kind.
  Left unscoped, anybody able to create the new kind for a chosen subject exhausts that subject's allowance — a targeted denial of service through a route built for the subject's own convenience.
- A **resource budget** (a vendor's daily send allowance, a spend ceiling, a connection pool) must stay UNSCOPED, counting every row that consumed the resource.
  Scoping it lets the two kinds each spend the full budget, so the deploy sends twice what the ceiling says.

The two live one line apart and read identically, so a sweep that "adds the conjunct everywhere" fixes one and breaks the other.
Write the asymmetry down at every site, because the next reader will otherwise make them agree.

A new kind of row ALSO needs the budget's condition added to ITS OWN writer: the per-subject caps are visible in the new code, the shared ceiling is in the old code, and a new route that never read it has no ceiling at all.

Measured: `SIGN_IN_MAX_PER_WINDOW` (90 sends/day, the mail provider's allowance) and `SIGN_IN_MAX_PER_ADDRESS` (5) were both counted over one table that gained a second purpose.
Scoping both to `purpose = 'sign-in'` fixed the lockout and created a 180/day bypass in the same commit; three review rounds were spent walking it back to scoped-per-address and unscoped-global, with the new route importing the global condition.

A review's SUGGESTED FIX can carry the inverse defect, since a reviewer sees the finding's own site and not the cap's purpose — accept the FACT, decide the direction yourself, and pin both directions with a fixture where the two counts DISAGREE (one row the per-subject cap excludes and the budget counts).
Two counts that agree on every fixture are one count, and a conjunct excluding everything reads as a perfect pass, so assert each count still SEES a row of its own kind.

Related: [[an-exclusion-set-must-not-include-the-catch-all]] · [[a-filter-applied-twice-needs-a-disagreeing-fixture]] · [[scoping-a-transform-does-not-narrow-its-population]]
