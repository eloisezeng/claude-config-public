---
name: a-ready-written-facts-block-can-pin-a-superseded-head
description: A handed-forward review facts block pins the head that existed when it was WRITTEN, and the commits after it are exactly the risky ones
metadata:
  type: feedback
scope: global
---

A predecessor that writes the review panel's facts block, then keeps working, hands you a block whose
snapshot sha and diff range name the head AT WRITING TIME. The brief calls it "ready-written" and
tells you to paste it unchanged, so the one line nobody re-reads is the one that decides what the
lenses are reviewing.

The commits between that sha and the pushed head are the WORST ones to lose, because the reason the
window kept going was usually a gate refusing: a pre-push hook, a typecheck, a red suite. A fix landed
under that pressure is small, late, unreviewed, and routinely a CONTRACT change — mine turned
`reachedThePerPhraseQuestion` from `boolean` into the predicate `plan is LessonPlan & { phraseOnes:
PhraseOne[] }`, which narrows at every call site. Three lenses pinned to the older sha would each have
read code that no longer existed, and the contract lens would have reviewed the shape the fix deleted.

So: diff the block's sha against the head you are about to review BEFORE launching, and read every
commit in between. Then correct the block rather than appending to it — re-measure the range (mine
went 61 files/14 commits to 61 files/15 commits, so the FILE COUNT was unchanged and only the commit
count moved, which is how a stale pin survives a sanity check), re-verify every line/line-range
citation in the new snapshot, and add each inter-sha commit to the KNOWN list WITH its reason, while
explicitly inviting a finding against the reasoning rather than the fact.

Sweep the block for claims the later commits FALSIFIED, not only for the sha: mine still said the
database-gated rows "had not run yet", which the pre-push gate on the new head had already disproved
by printing its `db:` line and passing. A stale negative like that buys a whole finding at full
severity, and the lens is right to file it.

**Why:** a facts block is the one artifact in a panel that no lens can check, because it is the
premise every lens is told not to re-verify — `[[an-inherited-environment-fact-is-a-stale-measurement]]`
· `[[review-the-commit-that-is-checked-out]]` · `[[a-paraphrased-facts-block-entry-can-invert-its-decision]]`.

**How to apply:** before launching any panel from an inherited facts block, run
`git log --oneline <block's sha>..<head you will review>`; if it is non-empty the block is stale by
construction. Verify the correction mechanically — I grepped each prompt and required 3 occurrences of
the new head, 2 of the base and ZERO of the superseded sha before any lens started.
