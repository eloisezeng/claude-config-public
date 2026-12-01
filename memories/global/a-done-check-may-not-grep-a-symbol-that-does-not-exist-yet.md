---
name: a-done-check-may-not-grep-a-symbol-that-does-not-exist-yet
description: A done-check grepping an identifier nobody has chosen yet is unsatisfiable by construction and reads as unfinished work, while the removal-shaped check recommended instead fails OPEN on a wrapped sentence or a mere mention, so prove both directions before handing one forward
scope: global
metadata:
  type: feedback
---

When writing a lane's or handoff's `done-check:`, never grep for a symbol that does not exist at
the moment you write it. A brief is authored BEFORE the implementation, so any identifier it names
is a guess about a naming decision somebody else has not made yet. When they pick a different name
— and a good implementation often changes the shape, not just the name — the check can never pass
however correct the work is, `--close` refuses, and the lane reads **open** while the fix sits
merged and deployed.

That failure is invisible in exactly the wrong direction: an unsatisfiable done-check and genuinely
unfinished work produce the identical signal, so the next reader re-investigates a solved problem,
or, worse, re-implements it.

**Measured 2026-11-21.** A brief declared
`done-check: … git grep -qE "valuingStartedAt|batchGrace" …`, both names invented while
recommending that a wall-clock deadline be re-anchored to elapsed time. The implementer did
something better — it removed the wall-clock input entirely and keyed the decision on the valuing
RUN's reported success — so neither name was ever written. The lane read open for four days after
the fix was on `main`.

**The mirror image, measured 2026-11-28: a failing positive side can be a claim about the CODE.**
A handoff declared `done-check: … git show origin/main:shared/src/generated/constants.ts | grep -q
'mirror' …`, naming a file that exists and a token the implementation did in fact use
(`mirror_video`). It was still unsatisfiable on arrival, for a reason the author could not have
grepped for: that GENERATED file did not carry that kind of value at all, because the generator's
key list omitted the vocabulary. Running the check on turn one, rather than at close time, is what
surfaced the real gap — the specification claimed the browser bundle carried the vocabulary and the
code did not — so the two corpus keys were added and the check became satisfiable by doing work
nobody had listed. So read a done-check's failing positive side as TWO possible facts, and settle
which: the check is wrong, or the end state it describes is correct and part of the work is
missing. The second is the one that pays.

**Write the predicate against something that already exists:**
- The **REMOVAL** of the symbol being retired, which you can name today:
  `! git grep -q DAILY_BUY_LIST_SEND_HOUR_UTC origin/main -- <path>`.
- The lane's own measured defect, re-measured: a row count, an inlet depth, a send's coverage.
- An artifact's existence: a merged PR number, a deployed commit, a card in a given status.

A removal-shaped check also survives a better-than-asked fix, which a symbol-shaped one cannot:
any implementation that genuinely retires the mechanism satisfies it, and none that leaves the
mechanism in place does.

**The removal-shaped check has its own two traps, and both fail OPEN. Measured 2026-11-30.** The
form recommended above is safer against a better-than-asked fix, and it is not safe by itself,
because a removal is checked by a grep and a grep is a claim about LAYOUT. I handed two such checks
forward for six open items; both looked exact, and both were already satisfied on arrival. The
first grepped a false SENTENCE in a docblock that the item exists to delete; the sentence wraps
across two lines, with the break falling inside the phrase, so `grep -c 'no field that can carry
code'` printed 0 against a file that plainly still contained it. The repair flattens the comment
continuations before matching — `sed -e 's|^[[:space:]]*\*||' | tr '\n' ' ' | tr -s ' '` — which
printed 1 on the live file and 0 on a copy with those two lines deleted. The second asked whether
any file OTHER than the symbol's home now names it, intending to detect that an uncalled helper
had gained a caller. Six tracked files named it, and every hit outside its home was a mention: one
was a comment, and one was a required-string literal inside a vocabulary guard. That check is
[[a-mention-is-not-a-property]] wearing a done-check's clothes, and it can never see the property
it was written for.

So prove BOTH directions of any check you hand forward, on the real artifact, before you write it
into the file: run it against today's tree and require the failing answer, then run it against a
COPY carrying the end state and require the passing one. A check whose two halves have not been
measured is a prediction about a layout, and where the subject is prose rather than a symbol, read
[[a-line-anchored-census-cannot-see-a-wrapped-term]] first. Where neither half can be measured
because the item may correctly end in a written RULING rather than code, say that in the file and
name the override, rather than shipping a check that covers the code-shaped items alone and exits 0
with the rest open.

This is [[a-declared-gate-command-may-never-have-been-run]] with the sharper edge that the check is
not merely unrun but unRUNNABLE, and it shares the shape of
[[a-guard-must-be-satisfiable-not-just-failable]]: prove the positive side can pass, against the
real artifact, before the check is allowed to gate anything.
