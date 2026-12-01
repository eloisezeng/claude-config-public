---
name: a-briefs-lane-list-cannot-include-its-authors-own-lane
description: Derive a handoff's lane-disposition set from the OPEN DISPATCH SET, never from the brief, which is structurally blind to its own author's lane and stale about the rest
metadata:
  type: feedback
scope: global
---

A brief's "close these lanes" list is written by a seat that is still live, so it CANNOT list its
own lane, and a retired seat cannot close one either — which means the author's lane is left open by
construction and arrives in the successor's lap unnamed. The list is also stale in the other
direction, because lanes keep closing between the writing and the reading.

So the disposition set is a MEASUREMENT, not an inheritance: list `~/.claude/ops/dispatches/` (the
open set, because a close removes the symlink, unlike `lanes/`, which keeps the file), intersect it
with the arc's subject, and read each entry's `session_uuid` by following the symlink. An entry whose
uuid equals your own dispatch's `retired_predecessor` is your predecessor's abandoned lane, and its
disposition is `superseded` by yours.

**Why:** measured 2026-11-23 on the your-project captions arc. The brief named four lanes to close. Two of
them (`.handoff-yt-captions-mirror-101a9513`, `.handoff-yt-captions-T9-onward-ca445f36`) were already
fully disposed, with neither a dispatch symlink nor a lane file, so closing them was impossible
rather than merely redundant. One lane that WAS open, `captions-ship-2-8f24d3d9`, appeared nowhere in
the brief: its `session_uuid` was `f1309118`, exactly my own dispatch's `retired_predecessor` — the
seat that wrote the brief I was reading. The real count was three closures against the brief's four,
and the one the brief could never have named was the author's own.

**How to apply:** before disposing of anything, `ls ~/.claude/ops/dispatches/`, follow each relevant
symlink with `readlink -f`, and grep it for `lane=`, `session_uuid=` and `retired_predecessor=`.
Settle YOUR lane's ownership the same way rather than from the injected `CLAUDE_HANDOFF_LANE` marker,
which can name a sibling's lane and is often unset in a shell — `--close` takes the key on the
command line and verifies no ownership, so a trusted marker closes a live sibling's lane as
completed. Reconcile the brief's list against the open set by NAME and argue each difference
already-closed / still-open / unlisted, rather than working the list top to bottom.
See [[the-injected-lane-marker-can-name-a-sibling-lane]] and [[ops-lane-ledger]].
