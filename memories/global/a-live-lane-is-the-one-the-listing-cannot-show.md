---
name: a-live-lane-is-the-one-the-listing-cannot-show
description: The ops startup listing renders lanes/*.md, and a lane being WORKED has no such file — so it shows stale work and hides live work
scope: global
metadata:
  type: reference
---

`~/.claude/ops/`'s startup listing is built by `hooks/inject-ops-lanes.sh` from `lanes/*.md` and their `status:` lines, so a lane with no FILE is not listed as open, not listed as owned, and not listed at all.
A lane `handoff.sh` registered with `lane_file_key=none` is exactly that lane, and its record lives under `handoffs/<doc>.md.dispatch` instead.

Measured 2026-11-20: `comm` between the three keys in `dispatches/` and the 245 `lane:` values in `lanes/*.md` returned **3 of 3** — every lane with a live dispatch was missing from `lanes/`.
So read the listing's "Open, no session on it — nobody is doing this work" block as what it is: a set drawn only from lanes with NO live dispatch. The lanes somebody is working are the ones it cannot print, which inverts the question the directory exists to answer.

Before trusting any claim about what is open or unowned, join `ls ~/.claude/ops/dispatches/` against those `lane:` values; a bare count over `lanes/` measures residue.
Do NOT hand-write the missing file for a live lane: `handoff.sh --close` writes both halves through the one writer in `hooks/lib/lane-status.sh` and has no file to update when `lane_file_key=none`, so a hand-made stub likely survives the close reading `status: open` beside a disposed record — the one state the README names as the worst the ledger has, because the lane then shows as open work with no seat and the next session redoes finished work.
File the gap as its own lane instead, with the count. Related: [[ops-lane-ledger]], [[the-injected-lane-marker-can-name-a-sibling-lane]].
