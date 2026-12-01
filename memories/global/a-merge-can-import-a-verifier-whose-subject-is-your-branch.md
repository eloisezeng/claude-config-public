---
name: a-merge-can-import-a-verifier-whose-subject-is-your-branch
description: Merging a base that changed CI imports NEW LEGS, and such a leg's first run is the first judgement of your branch — re-derive the leg list from the repo, never from the brief's count
scope: global
metadata:
  type: feedback
---

A brief that enumerates "the N legs" is a SNAPSHOT of the base at the moment it was written, and merging a base that changed CI adds legs to that list.
The added leg is not a new rule you must satisfy going forward: its FIRST RUN is the first time anything in the repository has judged your branch, so it is reporting defects your branch has carried all along, invisible to every leg the brief named.

**Why:** the leg list and your branch move independently, and the leg's population is your own code.
A mutation table, a vocabulary guard or a population census that the base gained is quantified over source your branch rewrote, so the first green base-side run plus the first merged run differ by exactly your edits.
Expect the inbound leg's findings to be YOURS and in scope, and fix them by the arc's own method rather than exempting them.

**How to apply:** after merging a base that touched CI, re-derive the leg list from the repository's own definition and reconcile it BY NAME against the brief's, arguing each gained leg rather than counting.
Run the whole set on the merged tree before any merge, and read the member summary: a run that stops at member 4 of 10 leaves six reading `skipped`, which means NEVER EVALUATED.
Attribute each finding by counting its anchor's matches at four commits — the branch point, the base, your pre-merge head and the merged head — because "matched at both the branch point AND the base, zero on my branch" names your edits as the cause with no argument.
Then prove the repaired leg's POSITIVE side, not only that its refusal stopped: a selftest that merely stops refusing may be refusing nothing.

Measured 2026-12-01 on the wave-3 G2 merge: `main` landed a `check:repo` whose legs include `mutate.py --selftest`, which was not one of the thirteen legs the brief named.
The merged tree's first full run exited 1 at member 4 of 10, naming three mutation rows whose `find` matched ZERO times — which arms nothing and reads MISARMED rather than SURVIVED, so each reported a weak test for a sound one.
All three matched once at the branch point and once on `main`, and zero times on the branch before and after the merge: the branch's own edits had moved them, across a new column, a dropped argument and two eras of schema version.
The file's own comments already recorded the same repair twice from earlier merges, making it the third instance of one class.
Re-anchored, the selftest reported all 193 mutants arming at 194 sites in 48 files.

Related: [[a-ratchet-lands-into-a-tree-that-kept-growing]] · [[a-guards-mutation-anchor-is-source-text-your-change-can-delete]] · [[replacing-a-list-with-a-glob-changes-the-set]] · [[a-subset-run-is-not-a-suite-run]] · [[merge-clean-is-not-merge-correct]]
