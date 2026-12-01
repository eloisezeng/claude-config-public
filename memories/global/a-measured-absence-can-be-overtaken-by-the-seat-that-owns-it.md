---
name: a-measured-absence-can-be-overtaken-by-the-seat-that-owns-it
description: A brief naming another seat as owner of a change makes that change's absence a RACE, not a fact — census the open pull requests for the artifact before building it
metadata:
  type: feedback
scope: global
---

When a brief says another seat owns a change and you measure that the change is not there, you have measured a RACE and not a fact: the owner is mid-flight, and your measurement expires the moment they push.

Before building anything a brief attributes to someone else, census the **open pull requests for the ARTIFACT**, never only the branch the brief names and `main` — `gh pr list --state all --limit 10 --json number,headRefName,createdAt,title` plus `git show origin/<their-branch>:<file>`. A branch can be an ancestor of `main` and still gain the content afterwards, so "merged" and "the content landed" are two questions and `git merge-base --is-ancestor` answers only the first.

Measured 2026-11-28: a brief said "the `d1_databases` binding is on branch X and the dispatching session is merging it". Both halves read false — the grep found nothing on `main` or on X, and X was already an ancestor of `main`. Both readings were correct when taken. Ten minutes earlier that session had opened a pull request from X carrying the binding, and it pushed the block after my read. I built the whole change, ran the suite, pushed, and opened a duplicate.

**When you find the collision, do not race it: compare and withdraw.** Theirs was the stronger change — it narrowed the handler's environment to the one binding it may read, where mine only asserted over the text that no database token appeared — and it fixed two files mine had not. The right actions, in order, were to post the ONE finding my duplicate work had produced that theirs lacked (its member scan could not see `const { DB } = env`), close mine naming theirs, and mark my branch retired so no later seat builds on it.

Related: [[grep-the-ledger-for-the-artifact-not-your-lane]], [[wait-on-the-contended-resource-not-the-sibling]], [[an-inherited-environment-fact-is-a-stale-measurement]].
