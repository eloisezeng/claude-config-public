---
name: a-frozen-baseline-guards-name-is-a-historical-claim
description: A guard freezing "today's values are unchanged" cannot admit a new member into its list without making its own sentence false; split inherited from added, freeze both, assert union and disjointness
metadata:
  type: feedback
scope: global
---

A guard whose name is a HISTORICAL claim — `today's absolute ports are unchanged at F's base`, `the shipped defaults match the pre-migration ones`, `these N files are the set that existed before the table` — closes itself with a completeness assertion like `assert.deepEqual(Object.keys(FROZEN).sort(), [...MEMBERS].sort())`.
Adding a legitimately new member reddens that assertion, and the obvious repair is to add a key to `FROZEN`.
**That repair makes the test's own sentence false about itself**: a new member was never hard-coded anywhere, so "unchanged" is not a claim that can be made about it, and the guard quietly becomes a list of current values wearing a historical name.

Split the list in two — the inherited members and the ones added since — freeze BOTH, then assert two things: the union equals the live member set, and the two lists share no member.
The union keeps the direction a bare `Object.keys` comparison gives you (a member in neither still reddens); the disjointness keeps the direction the split would otherwise lose (a member silently migrating from the historical list into the new one).
A member added later goes in the second list with its own frozen value.

Expect the same change to redden every DERIVED count the guard pins beside it, and read those separately: each one's property is usually unchanged while only its literal moves (measured on your-extension-project's port table, adding a fifteenth offset: ports per band 90 to 100, a 40-apart overlap control 50 to 60, the offset span 89 to 99, with no collision property violated).
Move each to its measured value and keep it a LITERAL — never convert it to a derivation of the thing under test, which is how a count that could fail becomes one that cannot — and fix the prose naming the old count in the same change, because `fourteen sites` in a comment above a fifteen-member table is the next reader's wrong premise.

Related: [[a-guard-must-be-satisfiable-not-just-failable]] · [[replacing-a-list-with-a-glob-changes-the-set]] · [[a-derived-population-guard-reddens-when-the-world-moves]] · [[plan-assertions-need-reachable-alternatives]]
