---
name: an-acceptance-gate-keyed-on-one-pull-request-makes-merging-one-shot
description: An acceptance check that discovers a group's pull request by branch pattern and refuses two merged matches makes the merge a one-shot resource, so merging the first green slice destroys the row for ever
metadata:
  type: feedback
scope: global
---

An acceptance gate that identifies work by its PULL REQUEST, rather than by content alone, usually
refuses an ambiguous answer — and "more than one merged pull request matches this branch" is ambiguous.
That single refusal converts merging from a repeatable act into a ONE-SHOT resource, and the standing
rule "merge whenever it is mechanically safe" then destroys the thing it was meant to serve: the first
green slice spends the group's only discoverable merge, and every later piece of the same requirement
has no way to be attributed.

So before merging anything a gate will later judge, READ THE GATE'S DISCOVERY RULE, not only its
criteria. Measured 2026-12-01 on your-extension-project wave-3 group G1a: `your-extension-project-wave3-group-acceptance.sh` finds the
group's pull request with `^(worktree-)?(your-extension-project-)?wave3-g1a$` and carries
`if len(merged)>1: sys.exit(1)`. Thirteen content criteria were owed, one was built, and merging that
one would have left twelve with nowhere to land. The branch stayed open as PR #208 and later commits go
onto the SAME branch.

Three things follow.

An OPEN pull request on the pattern-matching branch is the self-protecting shape, because the host
refuses a duplicate pull request for the same head branch, while a merged one leaves the trap armed for
whoever naturally reuses the obvious branch name. Prefer keeping it open over merging early and warning
the next session in prose. Open it as a DRAFT, which is stronger again: a plain open pull request is
still merge-able by any sibling seat or by a successor obeying its own merge-on-green preamble, and a
draft cannot be merged at all until someone marks it ready, so the protection is mechanical rather than
a prohibition somebody has to read. Put the gate's own refusing line in the body, and tick the lane
checklist there as each criterion lands, so the one artifact that cannot be merged early is also the
one that says how far the group has got.

Holding that merge is NOT the forbidden kind of hold. Pushing makes the work durable on the remote, so
nothing is risked by the wait, and the reason is mechanical and stated — a one-shot resource with 12 of
13 requirements unmet — rather than a request for anyone's permission. Say the reason; never ask.

A successor inherits a system prompt that MANDATES merging on green, which a handoff file cannot
outrank, so re-send the constraint as a live `SendMessage` after dispatch, quoting the gate's own line.

Related: `[[a-declared-gate-command-may-never-have-been-run]]` ·
`[[merge-green-prs-without-asking]]` · `[[a-precondition-guard-cannot-gate-the-last-step]]` ·
`[[a-briefs-description-of-its-own-done-check-may-name-a-replaced-check]]`
