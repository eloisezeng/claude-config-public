---
name: a-gates-census-grepping-the-brief-enrolls-its-own-discoveries
description: A completeness gate that derives its owed set by grepping the brief enrolls every discovery lane that brief files, then fails closed forever — and the gated party may not be the one to repair it
metadata:
  type: feedback
scope: global
---

A gate asking "is this group's work complete?" needs an owed set, and the cheap derivation is a grep over
the group's own brief for every lane slug it mentions. That rule composes with a fail-closed arm —
"this lane has no criterion, returning non-zero" — into a third rule nobody wrote: **a seat that files a
discovery lane and names it in its own brief adds that lane to its own owed set.** Filing a finding is
then the act that makes the gate permanently unpassable, and the brief is where a seat is instructed to
record findings, so the defect fires on correct behaviour.

The grep is also not a list anyone wrote down as owed. It cannot tell an owed lane from a lane the brief
merely cites as context, a sibling group's lane, or the lane the group opened an hour ago.

**Why:** measured 2026-12-01 on the your-extension-project wave-3 group gate. `lanes_of_group()` kept every backticked
`(YYYY-MM-DD-)?your-extension-project-<words>` slug in the brief whose lane file existed, and `run_crit`'s `*)` arm printed
`has no criterion; failing closed`. The G1a brief named thirteen owed criteria; the gate collected a
FOURTEENTH, a finding the previous seat had filed that day, and exited 1 on it. My own discovery lane had
the same shape and would have done it again.

**How to apply:** make the owed set something a human WROTE DOWN as owed — a machine-readable list in the
brief — never a set a grep inferred, and never a hand-typed exemption list beside it, because an
exemption list is a deny list and reads green the first time someone forgets an entry. An `opened:`-date
exclusion is worse than both: it silently exempts a genuinely late-filed owed lane, and reports the group
complete rather than reporting the lane.

Two further rules follow. **Do not repair a gate that decides your own verdict** — that is
`[[a-gate-may-not-read-its-verdict-from-the-gated-party]]`, and the right move is to measure the defect,
write up the candidate repairs with their costs, and route it to a party the gate does not gate. **Do not
drop the backticks to dodge the census**, which turns the gate green while the finding stays unanswered:
a slug written to evade a guard is the same defect wearing a disguise, and closed is the safe direction.

When such a gate reads non-zero, say plainly that its POSITIVE side is UNPROVEN rather than reporting the
group as failing — see `[[a-declared-gate-command-may-never-have-been-run]]`. Check too whether the gate
measures the ref you think: this one measured `origin/main` until passed `--requirements-at <sha>`, so
every criterion read unanswered however much the branch held.
