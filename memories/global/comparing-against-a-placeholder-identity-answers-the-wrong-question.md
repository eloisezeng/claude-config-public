---
name: comparing-against-a-placeholder-identity-answers-the-wrong-question
description: A local placeholder standing in for an identity the system does not hold makes every comparison with a real id answer "different", so a verdict derived from it marks every local record as foreign
metadata:
  type: feedback
---

A placeholder identity — `{ id: "you", name: "You" }`, `"local"`, `"anonymous"`, a zero uuid — is not a value in the same space as a real id, so `a.id === b.id` involving one is NOT a comparison of identities: it compares "we know this one" against "we know that one". Any user-visible verdict read off it is therefore wrong for the whole population the placeholder covers, and the branch that LOOKS right in review is the one that fires for everyone else.

**Why:** the placeholder is a third state wearing the type of the first two, so the compiler, the tests and a reviewer all see a well-typed equality. The defect only appears once you ask which real-world populations each side of the comparison can hold — and the answer is usually that one side can never hold a real id at all.

**How to apply:** when a comparison's operand can be a placeholder, name the three states before writing the test, and make the placeholder's own PRESENCE a case rather than an input to the equality. Then ask what the system actually knows: if it holds no real identity anywhere (grep the identity type — mine carried only a session token, an installation id and a count, while the real `acct-…` was minted server-side and never sent back), the comparison cannot answer the question being asked of it and the right remedy is a new state, not a better comparison. Pin the PRECEDENCE between the states with its own row, because no rendered surface can see the order, and mutate the order to prove the row. Measured: `forkDisposition` compared a copy's author with its source's to decide a "Fork" mark, and the copy's author was always the local placeholder, so a person copying their OWN published Template was marked as having forked a stranger's; the fix was a fourth state, "not shared yet", keyed on the placeholder itself. The reviewing lens had recommended an option whose premise was that a real account id was available when signed in, which measurement falsified — see [[a-chosen-options-premise-may-be-false]] and [[a-sentinel-accessor-carries-two-meanings]].
