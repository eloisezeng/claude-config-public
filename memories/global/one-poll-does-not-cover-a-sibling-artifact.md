---
name: one-poll-does-not-cover-a-sibling-artifact
description: A correct poll on one artifact does not synchronise an unpolled read of a second artifact from the same async producer, and a merge that adds startup work widens the gap into a low-rate red that accuses the merge
metadata:
  type: feedback
  scope: global
---

A poll waits for the artifact it NAMES, and for nothing else the same producer also makes.
Where one async step places several things — a content script that applies features AND draws its own chrome, a worker that writes a row AND emits an event, a build that emits a bundle AND a manifest — a correct `expect.poll` on the first leaves every later read in the same test unsynchronised.
The later read looks safe because the poll above it is right there, and it reads as the end of a wait rather than the start of an unguarded one.

**Why:** the failure is a LOW RATE, which makes it look environmental rather than structural.
Measured 2026-11-29 in your-extension-project: a revisit spec polled `appliedBlocks(page)` and then read `document.querySelector("your-extension-project-pill")` once, unpolled, and asserted it; the pill is built by `createPageChrome` in its own step, so "the blocks are on the page" never implied "the pill is".
It failed about one run in nine, and the red arrived on a merge commit whose diff could not touch that spec — so it accused the merge.
Attribution needed a rate on BOTH sides alternating, 18 runs each: the branch point failed 0 of 18 and the merged tree 2 of 18.
The merge had not introduced the race; it WIDENED the window, because the incoming work joined the same startup that places the second artifact.
That is the general shape: anything that adds work to a shared producer converts a latent unsynchronised read into a measurable rate, and the blame lands on whoever merged.

**How to apply:** when a test polls for one product of an async step, treat every later read of that step's OTHER products as unguarded and give each its own poll on its own presence — the product's completion signal, never a bigger constant.
Fix it at the SHAPE: the old read could return `null` and fail, and a polled read cannot assert before the thing exists, which is why N green runs are corroboration and the shape is the proof.
Keep every claim the single read made, and prove the polled assertion still fails — arm the control on a COPY of the file (expect a name that cannot exist) so no fault is ever armed in the tracked one.
Then sweep the class: a read of this shape inside a HELPER that returns `null` for an absent subject is fine, because its caller can poll it; only a direct read-then-assert is the defect.
Related: [[a-poll-on-the-source-value-does-not-wait-for-the-derived-state]], [[an-intermittent-failure-is-a-rate-not-an-environment]], [[a-presence-assertion-passes-on-the-apps-own-fallback]], [[a-ratchet-lands-into-a-tree-that-kept-growing]].
