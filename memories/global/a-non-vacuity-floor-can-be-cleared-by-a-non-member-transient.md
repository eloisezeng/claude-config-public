---
name: a-non-vacuity-floor-can-be-cleared-by-a-non-member-transient
description: "A `count >= N` floor meant to prove an observation was not empty can be satisfied by a TRANSIENT that is not a member of the population it counts; a change elsewhere that shrinks the real population turns that transient into the only thing clearing it"
metadata:
  node_type: memory
  type: feedback
  scope: global
---

A guard that proves an observation is not vacuous usually does it with a floor: `observed.length >= N`.
That floor silently has TWO populations — the members it means to count, and everything else the
observation happens to sweep up. A transient from the second set clears the floor exactly as well as
a real member, and nothing in the assertion can tell them apart.

The failure mode is not the transient; it is a change ELSEWHERE that shrinks the real population by
one. The floor's VALUE never moves, so no diff touches it and no review flags it, while the margin
between the floor and the durable population collapses to zero. The floor becomes an equality in all
but name, and from then on a transient being in flight at sampling time is the only thing clearing
it. That holds on a quiet machine and fails on a loaded one, which is why the red arrives in CI from
a commit whose full local suite passed.

**Why:** measured 2026-11-24 on your-other-project. A boot-tree guard asserted
`samples[0].length >= SERVICE_PROCESS_TOTAL + 1`, the `+ 1` documented as "plus the launcher itself".
`scripts/start.sh` does not appear in the sampled set AT ALL; the tenth row was `sleep 0.5` — the
launcher's own `sleep "$SUPERVISE_POLL_STEP_S"` — beside three `esbuild --service --ping` children.
A sibling commit then took the worker's `tsx` wrapper out of the tree, dropping `worker ×3` to `×2`:
the floor read the literal 10 before and `9 + 1` after, identical values, while the durable tree lost
a process. `main`'s nightly went red, every pull request whose affected-test set reached the file went
red, and a full local run of 34,683 tests passed on the same commit.

**How to apply.** When a floor and a derived total differ by a hand-written term, make the term NAME a
member and then go and find it in a real observation — a term describing a process, row or file that
never appears in the sampled set has always been cleared by something else. Suspect this class
whenever a count-floor red follows a change that REMOVED a member elsewhere, and read the floor's
history: an unchanged value across that change is the tell, not a reassurance.

**When two candidate causes are indistinguishable, fix the REPORTING half first.** A bare
`expected 9 to be greater than or equal to 10` names no member, so it cannot separate "a member is
absent" from "a member had not yet appeared", and either guess ships the wrong fix. Make the failure
print the observed SET; the measurement then chooses the fix. Here it printed the tree and named
`sleep 0.5` on the first run, which refuted the arithmetic hypothesis the source comment had invited.

Also prefer the SETTLED observation to the first instant: a floor over `samples[0]` asks whether the
population was complete at one moment, while the property is almost always about the window, and
sibling assertions in the same file usually already quantify over all samples. Fixing both halves
weakens nothing when the exact per-member counts are asserted separately — keep those, and prove the
floor still reads the real observation with a mutant that raises it.

shape, in waits rather than counts), [[a-guard-must-be-satisfiable-not-just-failable]],
[[a-missing-check-may-fail-loudly-at-the-wrong-subject]] and
[[an-intermittent-failure-is-a-rate-not-an-environment]].
