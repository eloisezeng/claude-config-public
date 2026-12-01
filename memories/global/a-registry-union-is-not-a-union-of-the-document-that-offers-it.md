---
name: a-registry-union-is-not-a-union-of-the-document-that-offers-it
description: Two branches each adding a member to a shared vocabulary merge as a clean union of the REGISTRY while the shipping document that offers the member to people stays un-unioned — so the feature is registered, implemented, tested and green while being unreachable; and a completion check that greps the registry entry passes on exactly that state
scope: global
metadata:
  type: feedback
---

When your branch adds a member to a shared vocabulary and a sibling branch adds four of its own, the conflict you plan for is the REGISTRY — the kinds list, the settings map, the fixture producer, the vocabulary guard — and resolving all of it as a union by construction feels like the whole job.
It is not, and the half that is missing has no conflict and no diff line.

**The registry says the member EXISTS. A separate document says a person is OFFERED it.** The shipping template, the default configuration, the menu, the route table: whichever document routes a real person to the feature is usually a file the OTHER side added, so git has nothing to conflict on and the merge is clean. Your member is in every list that enumerates what is implemented, and absent from the one list that decides what anybody gets.

Everything downstream reads green, which is why this survives a review.
The typecheck passes, because nothing is missing a type.
The suite passes, because the sibling's own test asserts its document's EXACT member list and that assertion is still true — so the omission is not merely unnoticed, it is PINNED by a passing test.
The feature's own tests pass, because they build their own fixture documents that do offer it.

**Measured 2026-11-28** (your-extension-project your-project item 7, review round 3, after two clean rounds): the merge united `genius_pane` into the block registry, the settings, the fixture and the vocabulary guard, and the shipping `DANCE_TEMPLATE` kept exactly its four sibling features. `grep -rn 'genius' extension/src/panel/` returned NOTHING, and `panel-your-project-template.test.ts:99` asserted the four-member list and passed. A person applying the template the product ships would have got four rows and no Lyrics row, with the whole surface the item was built for unreachable.

Two things follow.

**Ask of a merge "what document hands this to a person?", not only "what lists it?"** The question has to be asked at merge time, because the obligation did not exist before: at the branch point that shipping document DID NOT EXIST on either side, so no earlier review could have found it. The first moment both halves are in one tree is the first moment the gap is real.

**A completion check that greps the registry entry is necessary and NOT sufficient, and it reads identical in both states.** `git grep -q '<member>' origin/main -- <registry path>` passes on a member nothing offers. Point the check at the document that routes a person, or say plainly when you close that it only proves the member is registered.

Related: `[[a-clean-merges-defect-hides-in-the-other-sides-new-file]]` is the same blindness in the other direction (a value re-inlined in the other side's new file), `[[measure-a-lanes-inlet-not-its-enable-flag]]` is the running-system form of the same question, and `[[a-pure-decision-with-no-caller-passes-every-test]]` is its single-function form.
