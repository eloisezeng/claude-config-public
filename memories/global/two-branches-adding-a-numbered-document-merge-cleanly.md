---
name: two-branches-adding-a-numbered-document-merge-cleanly
description: Two branches each adding the NEXT number in a sequence (an ADR, a migration, a spec) pick the same number and merge cleanly, because the filenames differ; take the number at merge time from the target branch, and expect a single-file declaration registry to make every declaring branch overlap every other one
scope: global
metadata:
  type: feedback
---

A repository that numbers documents in a sequence — architecture decision records, migrations, numbered specs, runbooks — hands every branch the same next number, because each branch reads the sequence from the same base.
Two branches then add `0005-a.md` and `0005-b.md`, the filenames DIFFER, and git merges both without a conflict.
The directory ends up holding two documents numbered 0005, and nothing mechanical sees it: a guard comparing the FILE SETS two branches change reads these sets as disjoint, so it goes green on exactly this state.
The collision is visible only to a person reading the directory after both have landed.

Take the number at MERGE time, from the target branch, not at authoring time.
`git ls-tree --name-only origin/main <dir>/` re-read immediately before merging is the measurement; a number chosen when the branch started is a claim about a base that has moved.
Renumber on the branch that lands SECOND, as part of its merge, and never speculatively in advance — a branch that renumbers early and then lands first recreates the same collision one number along.

Renumbering is not a rename, so cost it before assuming the smaller branch should absorb it.
Every citation moves with the number: prose in a spec or plan, a comment block required to cite it, and — the expensive one — any guard KEYED on the filename.
A key is load-bearing in a way prose is not: a stale marker does not fail loudly, it silently reclassifies the branch as matching no entry, which is the state the guard treats as "declared nothing".
So the side that looks cheap to renumber can be the side whose number a guard reads.

Where such a guard's registry is a SINGLE file, declaring an overlap creates a second one in the registry itself.
A branch can only declare by editing that file, so any two branches that both declare necessarily overlap there, and the second one to run meets a refusal that has nothing to do with its own change.
Declare that file too, with that reason, and resolve it as a union BY CONSTRUCTION: each side adds one entry keyed on its own marker, so both survive and neither side's key, marker or reason is touched.
Expect the refusal to arrive minutes after a passing run, because what changed was a sibling's push and not your tree — which is the guard working, at the moment the collision became real.

Related: `[[a-ratchet-lands-into-a-tree-that-kept-growing]]` for the same class where the inbound member is a violation rather than a number, `[[merge-clean-is-not-merge-correct]]` for why a clean merge is not evidence, and `[[grep-the-ledger-for-the-artifact-not-your-lane]]` for how this one was found at all.

Measured 2026-11-26, your-project: a peer seat filed a ledger lane recording that two unmerged branches each added a different `docs/adr/0005-*`, with main holding 0001 to 0004.
Its recommendation — the second lander renumbers — was the right one, and reading that lane is what kept a silent duplicate off main.
The registry half was not foreseen by it and cost a refused merge: `scripts/merge.sh` refused the pull request on the `test_stage_boundary.py` overlap with `1 failed, 3095 passed`, every other check green, minutes after `ci-local.sh --fast` had passed at that same commit, because the sibling arc's implementing seat pushed its own declaration in the interval.
