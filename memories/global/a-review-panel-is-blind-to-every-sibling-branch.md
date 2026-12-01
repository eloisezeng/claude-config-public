---
name: a-review-panel-is-blind-to-every-sibling-branch
description: "a review lens reads ONE branch's frozen snapshot, so line citations decay on a sibling's merge and a measured \"zero files in common\" expires"
metadata:
  node_type: memory
  scope: global
  type: feedback
  originSessionId: 63532b4f-f8b4-46b0-a53a-6416fe9b4053
  modified: 2026-11-12T01:26:08.853Z
---

A review lens reads ONE branch's frozen snapshot, so it is structurally blind to every sibling branch, and the artifact that decays fastest is a LINE CITATION.

**Why:** a converged document's `file.js:NNNN` pointers survive every panel because no lens can see the open pull request that will shift them.
Measured 2026-11-11 on your-university_scheduler: a spec (798 lines) and plan (604 lines) cited `public/app.js` by line throughout, pinned at one sha, through three spec panels and one plan panel — while open PR #91 edited that file inside five of the same regions (`notOfferedBadgeTitle`, three hunks in `renderCourseList`, two in `rebuildGridWithBlocks`, and `renderSelectedList`, the change's primary site) for a net shift of about +47 lines.
A sibling landing first makes every pointer off by up to 47 and turns the shared function into a textual conflict rather than a clean merge.
In the same window a second open PR's file set GREW from 15 files to 18 between two readings, and one addition was a file a third branch's task list also edits — so two earlier sessions had recorded "the two branches touch ZERO files in common" as a settled fact when it was a measurement about a MOMENT.

**How to apply:** cite by SYMBOL in any document a reviewer will read against a tree that can move — `grep -n 'function <name>'` is the census, and the line a document prints is a stale pointer the moment a sibling lands.
Before implementing from such a document, re-resolve every line citation by symbol first.
Re-measure any "no overlap" / "zero files in common" claim at ACT time, listing the other side's files freshly, because the other side is somebody's live pull request and its author is still pushing.
Enumerate the OPEN pull requests touching your change's files as its own step, since no panel will do it for you — `[[merge-clean-is-not-merge-correct]]` covers the merge itself, and this is the earlier half: the citations and the overlap claim decay before the merge is even attempted.
