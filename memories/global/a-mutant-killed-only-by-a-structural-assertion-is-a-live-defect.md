---
name: a-mutant-killed-only-by-a-structural-assertion-is-a-live-defect
description: A gate spelled BOTH in a pre-read and in the conditional write it guards is outcome-equivalent for every sequential caller, so the end-to-end arc cannot kill the mutant that deletes it from the write — and a battery reporting a COUNT of failing assertions records that mutant as killed on a structural assertion alone, so attribute every kill to the ASSERTION LABEL and demand an outcome test driven from BELOW the pre-read's guard.
metadata:
  type: feedback
scope: global
---

A gate written twice — once in the read taken ahead of a conditional write, once as a conjunct of
the write itself — produces the SAME observable for every sequential caller. The read refuses
first, so the response, the rendered page and the refusal's bytes are identical whether or not the
write carries the conjunct. That is exactly the trap, because the two are not equivalent: the read
is a separate statement, and two concurrent requests carrying one token can both pass it before
either writes. A conjunct present in the read and absent from the write therefore refuses every
student correctly and leaves the race wide open, behind a suite that is entirely green.

**Why the battery does not tell you.** A mutation harness that reports `killed (N failing
assertions)` is reporting a COUNT. When the subject's structural assertion and its outcome rows
live in the same file, a mutant killed by the structural assertion ALONE is indistinguishable in
that report from one the outcome rows caught — and the structural assertion only proves the text of
the statement is what the spec quotes, which is a claim about the spec, not about behaviour. The
measured case: a conjunct deleted from an authorizing `UPDATE` reported `killed (1 failing
assertion, in: test_worker_signin)` while the end-to-end arc — link minted, address removed, link
consumed, refusal asserted byte-for-byte — stayed green, because the pre-read answered before the
batch was built.

**The remedy, both halves.** Attribute every kill to its ASSERTION LABELS, not to a file: head each
check's output in the log and read the labels back, which costs one `awk` and never a second run of
the suite. Then, for any mutant whose only killer is structural, write the owed OUTCOME test of the
statement itself: call the write path directly, from below the pre-read's guard, and assert the
AFFECTED-ROW COUNT — zero when the gate should refuse, exactly one when it should not, with the
control in the same block so the fixture is proved able to reach both. Build that fixture through
the real producer rather than hand-seeding it, because a hand-seeded row usually satisfies the
conjunct's other half and measures nothing.

**The same over-attribution happens between two ORDINARY cases, which is the cheaper and commoner
shape.** A mutant armed to prove case X can die on case Y whose assertion is incidentally sensitive
to the same edit — a `deepEqual` over a recorded sequence of calls is order-sensitive, so it also
sees a reversal, and the case written FOR the reversal never runs its own distinguishing claim.
The battery still prints `killed`. The tell is that the label beside the kill is not the case you
wrote for that mutant, and the remedy is a second mutant that isolates the untested half: measured
on one task, reversing two calls died on the routing case, so a fourth mutant that kept the ORDER
and took the ANSWER from the wrong call was needed before "answers with the first one's answer" was
measured at all.

Related: [[a-mutants-killer-is-decided-by-which-input-difference-the-assertion-rests-on]],
[[a-mutant-must-arm-where-the-consumer-reads]], [[a-mention-is-not-a-property]],
[[a-gate-may-not-read-its-verdict-from-the-gated-party]],
