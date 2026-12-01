---
name: a-guard-keyed-on-an-absent-property-admits-every-sibling
description: A guard that identifies one party by what it LACKS admits every sibling that lacks it too — enumerate every party that can reach the guard before reading the absence as an identity
metadata:
  type: feedback
  scope: global
---

A check written as "this party is the one WITHOUT X" names a SET, not a member, and the set is every party that also lacks X.
It reads as an identity test and is an absence test, so it passes for siblings nobody thought about — and it is written that way precisely because the positive discriminator was harder to get.

So before trusting such a guard, **enumerate every party that can reach it** and ask of each whether it has X.
The enumeration is usually a fact about configuration rather than code, and it is the whole answer: the parties that can send at all, the callers a choke point has, the roles a token can hold.
Then decide the disposition on REACHABILITY, not on neatness:

- Where the admitted siblings are all inside the same trust domain as the intended party, the absence test is **sufficient and the promise is wrong**. Correct the sentence — in the code's own comment, in the commit message's successor, in anything handed to a human — to say what it really refuses, and pin the admitted branch with a test that NAMES itself as decided and says why it crosses no boundary. That test is what makes the next change deliberate.
- Where an admitted sibling is outside that domain, the guard is a hole and needs the positive discriminator.

Tightening it to the positive form is a change of SHAPE at whatever the guard sits on, so if that is shared by many callers it is a review of the rule and not a hunk inside somebody's fix: file it with the measurement that would settle it, which is usually "run the real suite and read whether the platform reports the positive property at all".

**Why:** measured 2026-11-28 on your-extension-project's Chrome extension.
A security finding said the panel rendered any context's `flow.event` as your-extension-project's own reply, and the fix routed the panel through the one guarded receiver, where the rule is derived from the protocol table's `from` field.
A scoped re-review then found that the derived rule answers "is this the background?" by the ABSENCE of `sender.tab` — and the panel page and the settings page have no tab either, so each is accepted as the background.
The enumeration settled it: the manifest declares no `externally_connectable`, which the manifest's own test asserts, so the only senders are the service worker, those two extension pages and the content scripts — and a content script, the ONE context sharing a page with hostile content, always carries a tab and IS refused.
The fact was accepted, the remedy declined with that reason in writing, the over-strong comment corrected, and the admitted branch pinned for both pages, one of which the reviewer had not named.

Related: [[a-shared-choke-point-cannot-carry-a-bare-refusal]], [[repairing-an-over-strong-promise-writes-another-universal]], [[a-mention-is-not-a-property]], [[an-exclusion-set-must-not-include-the-catch-all]].
