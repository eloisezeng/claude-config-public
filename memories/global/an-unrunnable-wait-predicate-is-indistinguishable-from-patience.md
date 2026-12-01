---
name: an-unrunnable-wait-predicate-is-indistinguishable-from-patience
description: A wait predicate that cannot EXECUTE exits 127 on every check and reads as patience; the deadline then reports "GAVE UP on the condition" as if the condition were false — run the predicate once and read its exit code before arming
metadata:
  type: feedback
  scope: global
---

A `wait-until` predicate that cannot run at all is not a loud failure.
It exits **127** (`command not found`) on every single check, which the loop reads as "not satisfied yet", so it waits out the full deadline and then reports `GAVE UP on the condition after 3000s (51 checks, last exit 127)`.
That sentence names the CONDITION, and the condition was never evaluated once.

Measured 2026-11-25: a hold on a pull request's merge sat 51 minutes at exit 127 while the merge had actually landed 42 minutes in.
The cause was quote nesting — a `gh api graphql -f query='...' --jq "..."` spelled inside a predicate that was itself a single-quoted argument, so the inner quotes closed the outer string and the shell tried to run a fragment as a command.
Nothing in the loop's output distinguished that from a merge queue being slow.

**Why:** a failed command hands you an error, but an armed wait returns NOTHING, so a wait on an unrunnable predicate cannot be told from a wait on a slow world — and it reports upward as progress, which is the same shape as [[a-briefs-cause-plus-wait-is-a-hypothesis-you-can-sit-inside]].
The exit code is the whole diagnosis and it is free to read.

**How to apply:**
- RUN the predicate ONCE, in the foreground, and read `$?` BEFORE arming the loop. 127 means unrunnable, not unsatisfied. A 0 or 1 means it at least answered.
- Build the probe with a **positive control**: force the condition's opposite and require the predicate to return the other answer. A predicate that can only ever return one value is absent, not strict — [[absence-needs-a-probe-that-could-see-presence]], [[a-guard-must-be-satisfiable-not-just-failable]].
- Prefer a predicate with NO nested quoting: put it in a small script or a shell function, or use a `--jq` filter whose shape needs no inner double quotes. Quote nesting is the usual cause, and it is invisible in the armed form.
- When a wait reports GAVE UP, re-read the authoritative state yourself before believing the condition is false. The loop's last exit code is in that message for exactly this reason.
- A wait's exit status also lies through a pipeline: `… | tail -3` reports `tail`'s status, so the harness notification says exit 0 for a loop that gave up — [[a-control-must-match-the-probes-shape]].
