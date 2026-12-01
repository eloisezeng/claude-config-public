---
name: a-prohibition-about-your-work-may-not-be-tested-on-a-shared-refs-value
description: A gate asserting "my arc must not reach main" by pinning main's SHA tests a whole-repository fact, so any unrelated legitimate merge refuses every member of the population with a message naming the wrong subject — test the prohibition on your own work's identity, state what reachability leaves open, and evaluate a clause that sits behind a failing one by hand.
metadata:
  type: feedback
  scope: global
---

A prohibition is about YOUR work. A shared ref's value is about the whole repository. When a gate
spells the first as the second — `[ "$(git ls-remote origin main | awk '{print $1}')" != "<the sha
I read on the day the arc began>" ] && fail` — it is not testing your prohibition at all, and every
legitimate merge of every unrelated project in that repository falsifies it at once, for every
member of the population the gate covers.

Test the prohibition on the identity of your own work instead: `git merge-base --is-ancestor
"$MY_BASE_COMMIT" "$main"` refuses exactly when your arc's branch point has reached main and is
indifferent to everything else. Fail CLOSED on the two signals a sha comparison cannot tell from a
pass: an empty `ls-remote` answer, and a sha whose object is not present locally, where reachability
cannot be measured at all. State beside the assertion what it leaves open — commit reachability
cannot see a SQUASH landing, which puts your content on main under a fresh commit with no commit of
yours as an ancestor — so the check is NECESSARY AND NOT SUFFICIENT and a squash has to be ruled out
by CONTENT.

**Why:** the cost is paid at the worst moment and lands on the wrong party. The one moment such a
check runs is a lane being closed as completed, where a broken check is indistinguishable from
unfinished work, and its refusal NAMES YOUR ARC as having merged into main. The next reader debugs a
party that did nothing (measured 2026-11-29: a four-seat fan-out's done check pinned
`1c82343613266c4d87d9dfa6250424b75149f3ec`; the user merged her own unrelated exercise-timer pull
request, main went to `889d615`, then `a44c9d32` minutes later, and the gate began refusing ALL FOUR
seats — while `git merge-base --is-ancestor <branch point> origin/main` exited non-zero throughout
and `git diff --name-only` between the two shas named six files, every one of them under
`examples/exercise/`, sharing nothing with the tree the arc builds).

Two further things that fell out of the same repair. First, the repaired clause sat BEHIND an earlier
one, so a plain run never evaluated it: the integration clause refused the branch first, exactly as
it should, and the new clause was reached by nothing — so evaluate it BY HAND under the consumer's
own condition before believing it passes, which is
[[a-jobs-first-failing-step-hides-the-steps-behind-it]] applying to a shell script's clause order
rather than to a CI job's steps. Second, do not edit a shared gate mid-fan-out just because you can
see the defect: three siblings are measuring their own closes against it, and moving a gate under
them is worse than reporting it. Report it with every command and number, and let whoever holds the
arc's record make the change — mine was repaired within minutes of being reported.

**How to apply:** when you write a gate, ask what POPULATION its test quantifies over and compare
that with the population the claim is about; a mismatch is the defect, and it reads green until
somebody else acts. When you inherit one, read its source before trusting its colour, and expect
exactly this shape in any check that pins a branch head, a tag, a deploy token or a version string
it does not itself own. Related: [[an-inherited-witness-value-is-moved-by-any-other-actor]],
[[a-declared-gate-command-may-never-have-been-run]],
[[a-gate-may-not-read-its-verdict-from-the-gated-party]],
[[a-guard-must-be-satisfiable-not-just-failable]],
[[a-completion-gate-on-commit-ancestry-cannot-see-a-rebased-landing]],
[[a-hand-written-epoch-constant-fails-open]].
