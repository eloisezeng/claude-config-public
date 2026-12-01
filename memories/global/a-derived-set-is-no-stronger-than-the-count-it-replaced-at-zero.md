---
name: a-derived-set-is-no-stronger-than-the-count-it-replaced-at-zero
description: "replacing a pinned count with a derived SET is strictly stronger for every non-empty row and NO stronger at all for a zero row, because empty-vs-empty passes for a producer that never fills the group — so split each zero into rule or measurement and arm the mutant that empties the group"
metadata:
  node_type: memory
  type: feedback
  scope: global
---

Replacing a stale pinned COUNT with an expectation DERIVED from the data each run is the right move,
and it is strictly stronger wherever the derived set is non-empty: `"me" matches 70 course codes`
passed for any 70 courses, where the set equality names which 72 — and the pin had drifted by two,
silently, which is why it was being replaced.

At a ZERO row the same substitution buys nothing, and it is dangerous because it LOOKS like it did.
A pinned `0` and a derived `[]` are both satisfied by a producer that never populates that group at
all, so the derived form retires the suspicion without retiring the hole. Measured 2026-12-01 on
`agents/test_search.mjs`: 9 of 18 acceptance rows expected an empty code group, one expected both
groups empty, and the mutant `if (false) return 'code'` — a text query that never fills the code
group — **survived every one of them**, killed by exactly ONE assertion, the positive control.

So split every zero before you trust it:

- **A zero that is a RULE** is one-sided and genuinely assertable: the code route's own
  `case 'code'` returns only `'code'` or `null`, so its mention set is empty for any input, and the
  assertion still fails the moment the producer leaks one. That is strictly stronger than the five
  measured zeros it replaced, with no control needed.
- **A zero that is a MEASUREMENT** needs a positive control proving the group is FILLABLE at all,
  derived rather than typed. "A text query matches no course code" is not a rule, so the control is
  a derived query that does fill it — a bare course number, which takes the text route because the
  code route's own regex needs a leading letter.

The mutant that settles which you wrote is the one that EMPTIES the producer's group, not one that
changes which members it holds. Arm it, and attribute the kill to named assertions: a control whose
removal changes nothing is decoration, and a control that is the sole killer is load-bearing.
Beside it, arm the mutant for the input the helper exists to exclude — a mention group reading the
code as well as the title was killed only by the new derived set, 3 assertions, which is what made
the hand-written `mentionText` helper worth its duplication of `blobOf`.

Related: [[a-count-only-assertion-cannot-name-what-is-missing]] is the other direction and is still
true; [[plan-assertions-need-reachable-alternatives]]; [[absence-needs-a-probe-that-could-see-presence]];
[[a-guard-must-be-satisfiable-not-just-failable]]; [[a-mutant-must-arm-where-the-consumer-reads]].
