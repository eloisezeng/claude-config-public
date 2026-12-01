---
name: a-mutation-battery-is-bounded-by-the-module-it-ran-in
description: A per-item mutation battery earned honestly in both directions still certifies a product regression when every mutant and every case live inside the one module whose rule changed — the claim is bounded by the surfaces its assertions reach
scope: global
metadata:
  type: feedback
---

A mutation battery is evidence about the ASSERTIONS it ran against, and about nothing else.
Run both directions, kill each mutant by exactly its named test, assert the tracked files unchanged, and the claim is still bounded by the surfaces those tests touch.
When the fix changed a RULE that a user-facing surface reads, the battery's reach is the module and the regression lives one layer out, where no mutant was ever armed.

Measured 2026-11-20 on one convergence arc in a private project.
A review finding said a delete rule was reading the wrong predicate, and the fix made the rule's default-lesson exemption read the plan's OWN identity.
That fix was recorded `fixed` and mutation-verified in both directions: reverting the exemption was killed by exactly one named case, dropping the companion guard by exactly another, exit 0, tracked files unchanged.
It was also a real product regression. A user-made COPY of the bundled default record has its own identity, so it was no longer the default by the new test, and it was DELETED while its source was kept — on the page the user was looking at, the app offering its from-scratch empty state with her own label left orphaned beside a record that no longer existed.
The fix's own new unit case, `a copy OF the bundled default is still judged`, had written the regression down as a requirement, so the battery agreed with it.
What caught it was the FULL suite at the arc's last commit, one browser test, `e2e/copy-lesson.spec.ts:100`; restoring an exemption turned that red green in 12.7 s, which is what attributed it.
Both of the test's earlier assertions had passed on the app's own fallback, because the bundled default carries the same video id.

**The rules.** Never let a mutation claim stand in for the full suite on a fix that moves a rule: ask which SURFACE reads the rule, and whether any assertion in the battery renders it.
A new unit case authored in the same commit as the fix is the weakest witness there is, because it was written from the same reading the fix was — expect such a case to be INVERTED rather than weakened when a browser disagrees, and name the end-to-end test in it as the reason.
Where a fix narrows an exemption, pin the opposite direction too, so the exemption cannot quietly widen back.

