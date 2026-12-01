---
name: a-shipped-artifact-is-the-suites-fixture-base
description: Adding one field to a committed artifact re-populates every fixture that clones it, so a scattered e2e red across unrelated features is one root; take the census from the strip the fixtures already do, and attribute by running the SAME selection on both trees
scope: global
metadata:
  type: feedback
---

A committed artifact that ships with the product is usually also the fixture BASE for most of the suite.
Adding one field to it therefore moves every fixture that clones it into a different population, and nothing names the move: no compiler census, no diff line in any spec, no change to any assertion.

The signature is a red scattered across unrelated feature areas with heterogeneous surface causes, which reads as many defects and is one root.
Resist the temptation to triage it finding by finding; group the causes and ask what single value every one of those fixtures now carries.

**Why.** The your-project repo's `web/public/default-lesson.json` gained one `phraseOnes` entry — the user's confirmed "1" for ONE of the lesson's three answerable parts.
`sharingDecision` reads the PRESENCE of that field as "this row has been through the per-part question", so one answer out of three skipped the `legacy-single-one` escape and landed in the strict gate's `withheld` arm.
Two unrelated-looking consequences followed from that one verdict: `mayShare` went false, so `GET /api/cache/analysis/<id>` answered 404 for the row `e2e/helpers/seedCache.ts` seeds, and `asksForBeatOneOnReopen` went true, so opening the lesson showed the "Where is the 1?" screen instead of the player.
Measured: 20 failing e2e tests across 15 files, presenting as 13 per-test timeouts at 167,400 ms, 9 locator failures and 1 HTTP 404 — four unrelated feature areas (lyrics panels, recording, publishing, access passes) and one cause.
Both consequences were the DECIDED behaviour; the specs were what was stale.

**How to apply.**

Take the census from the strip the fixtures ALREADY do, never from a guess about which specs care.
These same fixtures each already deleted the artifact's shipped practice `window`, with docblocks giving exactly this argument — "leaving it in place would silently re-derive a different grid underneath those specs".
`grep -rn 'delete plan.window' e2e` named seven of the nine seams; the other two were explicit-spread fixtures that neutralised the field as `window: undefined`.
The new field goes beside the old one at every site, with the explanation written ONCE in the helper the siblings already cite.

Check that nothing whose SUBJECT is the new field loses it: the spec that is about the per-part question seeds its own `phraseOnes` and uses none of these helpers, so the strip retired no coverage.

Attribute with the SAME selection on BOTH trees, sequentially, not with a one-sided baseline.
A subset run at the base is refutable on its own — a subset is not a suite run — so the control that licenses it is identity: run the branch-side subset first and require its failing-name set to EQUAL the gate's full-suite set.
Measured here: branch 20 failed / 26 passed in 8.6 m with a name set byte-identical to the gate's, base 53 passed / 0 failed in 2.1 m.
The scratch base checkout needs its own `node_modules`, and when the branch touches neither `package.json` nor `package-lock.json` an APFS clone (`cp -Rc`) supplies it in seconds.

Where one spec needs more than a fixture line, ASSERT the new screen and act on it rather than probing for it conditionally.
A copy snapshots its source's plan, so the copy of a partly answered lesson opens on the question screen too; the spec now asserts that screen and presses its "Start the lesson" button, which pins the decided behaviour, where an `if (visible)` helper would silently pass once the screen stopped appearing.

Related: [[a-fixture-copied-from-production-pre-seeds-the-answer]] is the inverse — there the fixture inherited the value under test and could not fail; here it inherited a value nothing was testing and changed its population.
[[moving-an-answer-to-a-new-field-leaves-the-old-guards-reading-unanswered]] is the same field one layer down, in the product rather than the fixtures.
