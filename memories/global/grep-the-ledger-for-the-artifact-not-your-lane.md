---
name: grep-the-ledger-for-the-artifact-not-your-lane
description: Your own closed lane is not clearance to act on a shared artifact — grep the OPEN ledger for the ARTIFACT, because a sibling's audit of it may be minutes old
metadata:
  type: feedback
  scope: global
---

Before an irreversible outward-facing act on a shared artifact (a publish, a push to a
public remote, a deploy, a destructive migration), grep the open lane ledger for **the
artifact**, not for your own lane.

I pushed the public mirror on the strength of a lane **I** had opened, measured and
closed, whose own "Next" line said to push once a named suite went green. It did, and I
pushed. Twenty-three minutes later a sibling seat was dispatched to fix four measured
publishing defects in that same mirror, on a handoff whose second heading is **"Do NOT
push to the public remote"** — because two content decisions were open and belonged to
The user. Its audit found 8 files at public HEAD leaking real person names, a real product
name, schema identifiers and a vendor name.

The push turned out harmless, and only measurement says so: over its 721 added lines,
0 hits for any audited term, and all 8 leaking files were pre-existing by eight days.
But that is the outcome, not the reasoning. The reasoning was "my lane says go", and my
lane could not know about an audit written after it closed.

The asymmetry is the whole point. A lane you wrote records what **you** measured; the
ledger records what **anyone** measured. On a shared artifact those diverge constantly,
and they diverge fastest right after you finish work on it, because finishing is exactly
when a sibling is most likely to be auditing the thing you just changed.

So:

- Grep `~/.claude/ops/lanes/` and `~/.claude/ops/handoffs/` for the artifact's **name**
  (repo, remote, host, table) at act time — not for your lane's slug. Re-grep after any
  gap, since the window that matters is minutes wide.
- A closed lane is evidence about the past. Clearance is a property of the ledger **now**.
- When you discover afterwards that you acted inside someone's hold, measure the blast
  radius before saying anything about it, correct any overstatement in your own record in
  place, and hand the other party the fact they most need — for me that was the base sha
  their handoff had wrong, which my push had moved.

Related: [[ops-lane-ledger]], [[act-on-fresh-state-anchor-by-identity]],
[[shared-runbooks-reclaim-ownership-at-fire-time]],
[[a-token-sanitizer-cannot-see-a-topic-leak]].

A GREEN REVIEW IS CLEARANCE FOR ITS DIFF RANGE AND FOR NOTHING WIDER, which is the other
half of the same gate. I finished a fix round whose purchased review returned `approve`
with zero findings, and every mechanical gate on the pull request passed at once: checks
green on the exact head, the head reviewed equal to the head pushed, no conflict, the
full suite green on that commit, the deploy freeze reading `CLEAR`. The ledger grep for
the ARTIFACT then returned an open lane whose pointer was the very production file the
round had edited, holding a login-CSRF / session-fixation defect — a followed sign-in
link established a session with no check that this browser asked for it — and ending
"the finding is real and it needs the user's decision".

That `approve` could not clear it, and the reason is structural rather than a judgement
call: the verdict's reviewed range was two commits about one function, while the defect
was older than that range and outside it, so the review was silent on it by construction.
An `approve` scoped to two commits read as clearance for a 104-commit feature's
authentication design is the mistake.

What made it a GATE rather than a note was measuring whether the defect was already
shipped. It was not: the feature's two files did not exist on `origin/main` at all, main
was 0 commits ahead of the branch and 104 behind, so the merge was the act that would
FIRST put the defect into production — and a push to that branch builds production. A
defect already live is a reason to ship the fixes beside it; a defect not yet live makes
your merge the irreversible act.

So add to the act-time grep: ask what the verdict in your hand is a verdict ABOUT (its
diff range, its subject), and ask whether the act ships something for the FIRST time. A
hold you find this way is a gate failing, not timidity — and declining to merge on it is
not blocking a green pull request on approval, which is forbidden; it is the gate list
doing its job. State which gate failed, with the measurement, and put the decision in
front of its owner with the remedies already costed.

The same grep is owed BEFORE DIAGNOSING, not only before acting.
Measured 2026-11-29: I met a one-in-nine end-to-end red, measured its rate on both sides over 18 alternating runs each, found the mechanism and shipped the fix — and only afterwards saw that `~/.claude/ops/lanes/your-extension-project-revisit-spec-reds-once-in-three-full-runs.md` had been open since the day before, naming the same spec file, the same assertion line and the same `host: null`, carrying a prior measurement (one red in three FULL runs, where mine was 2 of 18 in isolation) and two memories naming candidate mechanisms.
That entry would not have handed me the answer, because its hypothesised cause was wrong, but it would have handed me the prior rate and the full-suite regime for free — and comparing the two is the only thing that revealed its cause was wrong at all, which is a fact the next reader of that lane needed.
One `grep -ril '<the artifact's filename>' ~/.claude/ops/lanes/` before the first measurement is the whole cost.
Related: [[a-briefs-cause-plus-wait-is-a-hypothesis-you-can-sit-inside]], [[one-poll-does-not-cover-a-sibling-artifact]].
