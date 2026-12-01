---
name: repairing-a-stale-pin-must-not-rewrite-dated-measurements
description: "A pinned value is a claim about the WHOLE subject, so unrelated legitimate work falsifies it while you are innocent — measure the PROPERTY with operands derived at run time, classify every occurrence by TENSE before editing one (a dated measurement is history, only a present-tense claim is the defect), repair by APPEND while another writer holds the artifact, and expect your own correction notice to go stale inside its own window"
metadata:
  node_type: memory
  type: feedback
  scope: global
---

A pinned absolute value (a branch sha, a head, a version, a count, a price) is a claim
about the WHOLE subject, so any legitimate unrelated change inside that subject
falsifies the claim while your own work is innocent of it.
The remedy is to measure the PROPERTY instead, deriving every operand at run time.

**The grep that finds the stale value cannot tell what each occurrence is doing.**
Two kinds hide behind one count:

- A **dated measurement** — "at the time of this seat's work, `git ls-remote origin
  main` read `1c82343`, untouched". It was TRUE when written and is still true about
  that moment. Rewriting it to today's value destroys the record and repairs nothing.
- A **present-tense claim** or a **gate** — "main must read `1c82343` for the whole of
  your window". This is the defect, because it is false now and makes a reader treat an
  unrelated actor's legitimate change as a violation.

**Classify by tense before editing anything, and report the classification rather than
disputing the count.**
Measured 2026-11-29: I told a peer to replace nine occurrences; it counted twelve by
its own rule and resolved the difference by classifying instead of arguing — nine were
dated history that must NOT change, one described a run that genuinely used the old
value, one was a sibling's correct attribution of the move, and exactly ONE
present-tense header claim was the real defect.
My instruction would have destroyed nine true records to fix one false sentence.

**Expect your own correction to go stale inside its own window.**
My notice naming the new value was overtaken before the peer read it, which is the
strongest possible demonstration of the thing it was correcting.
**A correction to a stale pin may not contain a fresh pin.**
State the property and derive both operands at run time; where a sha must appear at
all, mark it as a reading taken at a moment, never as the current value.

**Repair by APPEND when another writer holds the artifact.**
A body rewrite is a read-modify-write that loses whichever side wrote last, while an
append cannot lose the other writer's content; verify afterwards that the other side's
text is still present.
Settle who the live writer IS first: a handoff retires the dispatching seat, so the
party a peer asks ("you are writing it") may already be two handoffs upstream — read
the successor's `state` and `detail`, and take two size samples of the artifact.

**Name the probe's bound next to the probe.**
An ancestry test proves no commit landed BY IDENTITY and is blind to a rebase,
cherry-pick or squash landing of the same CONTENT, so say so in a comment or the next
reader takes exit 1 as proof of content absence — see
[[a-completion-gate-on-commit-ancestry-cannot-see-a-rebased-landing]].
Prefer the MOST sensitive subject: for "did my work land?", test the arc's EARLIEST
commit, since an ancestry test on the head is the weakest form.

Related: [[an-inherited-witness-value-is-moved-by-any-other-actor]] ·
[[a-ready-written-facts-block-can-pin-a-superseded-head]] ·
[[a-hand-written-epoch-constant-fails-open]] ·
[[an-inherited-environment-fact-is-a-stale-measurement]] ·
[[a-statistic-spanning-an-event-boundary-blends-two-regimes]] ·
[[two-copies-agreeing-by-name-may-differ-by-content]].
