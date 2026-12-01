---
name: merge-green-prs-without-asking
description: The user 2026-08-19 — never block a green PR on her approval; merge whenever mechanically safe, with interlocks and post-merge verification unchanged
scope: global
metadata:
  type: feedback
---

The user, verbatim (2026-08-19, after PR #301 sat green waiting on her word): **"don't ask for my approval to merge. always merge if possible."**

**Why:** Approval-gating merges was my practice, not her ask — it converted finished work into an open item on her plate. Her standing autonomy directives ([[standing-directives-are-standing-requests]], [[a-report-is-not-a-stopping-point]]) already meant approved work runs to completion; this closes the one exception sessions kept carving out.

**How to apply:**
- "If possible" means **mechanically safe**, not unconditional: required checks green on the current head, freeze/interlock signals clear (🟢 CLEAR, not UNKNOWN), no deploy or box-side long-running work in flight ([[merging-is-restarting-production]]), no conflict, and the head you merge is the head that was reviewed ([[review-the-commit-that-is-checked-out]]). If any of those is red, fix or wait — that is "not possible", not a reason to ask her.
- **Where the repo merges through a MERGE QUEUE, "merge" means ENQUEUE and stop** (her 2026-11-09 decision, after parallel sessions kept invalidating each other's gate: each one re-merged `main`, re-ran a ~30-min local suite, and found `main` had moved again — #581 was green at 04:11, #580 merged at 04:13, then 30 new commits and 8 conflicts). Run `gh pr merge <n> --auto` once your own checks are green. The queue owns "tested on the merged tree", the freeze re-check and the ordering, so do NOT re-merge `main` into your branch because `main` moved, do NOT re-run the full suite locally on a merged tree, and do NOT wait for an in-flight deploy (deploys queue behind each other; the freeze protects box work). Act only when the queue EJECTS the PR: a conflict or a red merge-group run is yours to fix, then re-enqueue. Detect a queue with `gh api repos/O/R/rules/branches/main --jq '.[].type'` containing `merge_queue`.
- Ship in SMALL pieces where siblings merge in parallel: a branch that lives hours collides rarely, one that lives days (97 commits) collides on every update.
- Post-merge duties unchanged: watch the deploy run pinned by YOUR merge SHA and verify the deployed artifact carries the change ([[watch-the-run-you-triggered]]).
- This supersedes the older await-her-word practice recorded in many session memories and handoffs; where a handoff says "hand back unmerged / stop before merge", merge instead once green — unless the PR belongs to another live session (don't grab a sibling's work).
- Decisions that remain hers are unchanged (new spend beyond approved envelopes, product/aesthetic picks) — but don't block the merge on them: ship the recommended default and make her pick a cheap follow-up.
