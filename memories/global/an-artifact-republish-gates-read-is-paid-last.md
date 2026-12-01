---
name: an-artifact-republish-gates-read-is-paid-last
description: Republishing an artifact mandates a Read of every line of its saved copy, a fixed window cost that must be paid in the same window as the publish — so take it after the edits, never first for orientation, and expect the first post-read resend to be refused and the byte-identical second to go through
metadata:
  type: feedback
  scope: global
---

Republishing an existing artifact at its existing link mandates one `Artifact action: "read"` plus a Read of EVERY LINE of the saved copy that read names.
That is a fixed, unavoidable context cost sized by the artifact, and it only counts in the window that publishes: ride a compaction or hand off in between and whoever publishes pays it again.

**Why:** a session that pays it FIRST, to orient itself before editing, buys knowledge it loses at the next boundary while still owing the read — so the cost is paid twice and the edits are never made.
This is sharpest where the injected preamble is already most of the window: measured 2026-11-27, a seat dispatched to apply 34 of the user's artifact comments to a 102KB mockup booted at ~230K of a ~334K compaction window, spent ~55K on the artifact read plus the mandated full-file Read in two passes, and applied ZERO comments before handing on.
The read is not the waste; taking it in the wrong ORDER is.

**How to apply:** plan the window backwards from the publish.
Distil the file into named anchors first — or inherit a predecessor's anchors — then edit with small scripted replacements that never load the whole file, and take the gate read immediately before the `Artifact` publish call.
Where a predecessor hands you a distilled table of what to change and where, that table REPLACES the orientation read: re-reading the file to check the table is the same defect one seat later, and a successor's `state.json` showing it reading the big file is the tell worth a live message.
Budget the read explicitly in tokens (about 28,000 for 100KB) and say in the handoff which window will pay it, and note that `Read` caps a single call near 25,000 tokens, so a 100KB page needs three calls with explicit `offset`/`limit`.

The gate's arithmetic is about CONTENT, never about intent, so settle the "did I lose published content?" question by MEASUREMENT before you argue it: `cmp` the saved copy against `git show <the-commit-the-live-version-was-published-from>:<path>`.
Measured 2026-11-27 on that same mockup, the live 102,633-byte version differed from its source commit in exactly three lines, all of them the publisher's own skeleton (`<!doctype html>…<body>` prepended, a blank line and `</body></html>` appended) — which proves the local successor file owes no merge, and that the refusal's "134 lines on the live page that yours lacks" were the deliberate deletions that WERE the deliverable.
That measurement does not excuse the read; it is what makes the resend correct.

The second publish call is CONDITIONAL, not the rule.
A publish whose content genuinely differs from the live version goes through on the first call: measured 2026-11-27, one call took the same mockup from version 5 to version 6.
The refusal appears only when the resent bytes are identical to an attempt already refused against a newer version, and its wording reads like a verdict — "identical content already refused against the newer version, resent unchanged" — while its own last clause invites the repeat, and the byte-identical second attempt publishes.
Never treat that refusal as evidence that content is missing: re-merging or rebuilding on it discards the deletions the round existed to make.

A brief that PLANS the gate into a dedicated fresh window is the shape that works: measured 2026-11-28, a seat dispatched with "republish as your FIRST action, with a fresh context" paid the gate on a 129,271-byte, 1,645-line page in four `Read` calls of about 415 lines each and published on the FIRST call, version 6 to version 7, with the rest of its window left for the work after it.
Per-call sizing is the practical lever: about 415 lines a call keeps each one under the cap for a page of this density.

That shape has a CEILING, and 150KB is roughly where it sits.
Measured 2026-11-28 on the next round of the same mockup, now 148,412 bytes and 1,915 lines: a seat dispatched to do nothing but republish booted at about 30K, and the gate's four `Read` calls of 400, 400, 560 and 555 lines took it to about 295K of the ~334K compaction trigger — the read alone was roughly 80% of the usable window.
The publish went through on the first call and the full verification after it (served copy read back, line-diffed against the branch file, 24 checklist strings counted, the ambiguous hits opened), the DONE line, the commit, the push and the lane close together cost about 32K, finishing near 327K with no compaction.
So a republish at this size fits in one window only if that window does NOTHING else, and a page much past 150KB does not fit at all: split it, with one seat for the gate and publish and a second for the verification and the report, and give the first seat the distilled anchors rather than any reason to open the branch file.

Related: [[measure-what-reaches-context-not-disk]] · [[handoff-at-boundaries-saves-tokens]] · [[reduce-token-burn]] · [[fleet-burn-budget]]
