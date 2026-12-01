---
name: a-necessary-flag-is-not-a-sufficient-one
description: A boolean the code sets before its own action is satisfied by any other actor's event arriving in the same window, so gating on it admits exactly the case it was written to exclude
metadata:
  type: feedback
scope: global
---

A flag the code raises before performing an action — `ownSeek`, `isSaving`, `suppressNext`, a
re-entrancy guard — answers "did I start something?" and NEVER "is this event mine?". The event it
gates carries no identity, so anything another actor does inside the same window satisfies the same
flag. Gating on it therefore admits the exact case it exists to exclude, and the defect is
unreachable from inside the fix: the flag is in the condition, so the condition reads correct.

**The test.** Ask what ELSE can set, or arrive during, the state the flag describes, and name that
actor. Then require the event to BE the one you started, by comparing it to the TARGET you asked
for, not merely by its arrival while a flag is true. Where the only reason a tolerance seemed
necessary was the mechanism's own imprecision, bound the acceptance to exactly that imprecision
(one frame, one tick) and derive it from the existing constant rather than writing a second literal;
everything further away is a different actor. Clear the target wherever the action ends, so no
pending marker outlives the thing it describes.

**Ship the rule as a pure function, not a condition at the call site**, with a case per combination
and `null`/refusal for every input that is not yours — the combinations are the whole content of the
decision, and a condition inline cannot be swept. Mutation-verify it by dropping the distance check
on a COPY and requiring exactly one named row to fail, quoting the value the mutant let through.

Measured 2026-11-29 (your-project userscript, `userscript-a6bedc52`): a fix re-derived a count-in's loop
floor from where the script's own seek landed, gated on a shared `S.ownSeek` boolean. A dancer's
scrub arriving while that seek was still pending moved the floor to HER position — with A=10 and a
landing at 6, a scrub to 5 made the floor 5 and read `in-count-in` instead of releasing the loop,
which is precisely what the flag was there to prevent. The counter-party review found it; the
authoring session could not. See [[a-mention-is-not-a-property]] for the sibling shape in guards,
and [[a-control-must-match-the-probes-shape]] for its control.
