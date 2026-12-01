---
name: a-capped-listing-manufactures-an-absence-proof
description: A directory listing piped through head/tail looks complete, so a file past the cut reads as nonexistent and the brief then prescribes creating what already exists.
metadata:
  type: feedback
scope: global
---

A listing you capped for context (`ls | head -20`, a tool's own truncation, a paged API's first page) prints a COMPLETE-LOOKING set, so a member past the cut is indistinguishable from a member that does not exist.
That absence then propagates as a measured fact: it gets written into a brief, repeated by the next leg, and the remedy it prescribes is to CREATE the artifact — which either duplicates a live store or overwrites it.

**Why the ordinary caution misses it.** `[[absence-needs-a-probe-that-could-see-presence]]` says name the write site a positive case would produce; that is satisfied here, because the directory IS the right artifact and the probe DID read it.
The defect is in the probe's WIDTH, not its target, and a capped listing reports no error and names no discarded count — the same shape as `[[measure-what-reaches-context-not-disk]]`.

**The rule.** Settle existence with a probe whose answer cannot be truncated: `ls -la <exact-path>`, `test -f`, `stat`, `git ls-files <path>`, `find -name`.
Never from a listing you capped, and never from a listing a tool capped for you.
Then confirm with the artifact's SIZE and mtime, because those two also date the claim: an mtime older than the absence claim settles it by ORDERING, which is what `[[re-read-cannot-tell-wrong-from-acted-on]]` demands.

**A second cap hides inside the same mistake.** After finding the file, a search INSIDE it for a name that was never used reads as absence a second time, independently.
Derive the key from the artifact (`grep -o` the real names and sort them) before concluding a key is missing.

Measured 2026-11-28: a brief said `~/.claude/ops/arc-rows-all-majors/` held "no `jobs.jsonl` at all — not a file with no rows, no file", and prescribed creating the ledger before any finding could be recorded.
The file was 53,893 bytes and 86 rows, mtime a MONTH before the claim.
The directory holds ~120 entries, `jobs.jsonl` sorts past a `head -20`, and the searched-for track name `matrix-b2` was never a track — the real ones were `diff-micro-b2-fix` and `diff-micro-b2-r2fix`.
Two legs carried the claim forward, and all five findings it said were unledgered already carried recorded outcomes.
