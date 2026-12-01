---
name: recording-a-decision-must-also-move-the-waiting-item
description: Writing the owner's answer into a decisions document leaves the work item that was waiting still saying it needs her, so set the item's own status to `decided` naming where the answer is, in the SAME change — a named decision id a classifier can see is a MENTION, never a disposition
scope: global
metadata:
  type: feedback
---

Recording an answer and releasing the work that was waiting on it are two effects that must happen together, and only the first one has an obvious home.
The answer goes into a decisions document; the item in the open-work ledger goes on saying `status: open`, and the seat that was blocked on it goes on saying in its own state that it needs her.
Every surface built from those then reports the question as still hers.
Measured 2026-11-30: a status report told her three already-answered questions were still open, because all three answers were in a repository's decisions file and none of the three items had been touched.

**So the write is one change: the answer, and the waiting item's own status set to `decided — <where the answer is recorded>`.**
`decided` is an OPEN status, not a closed one, because somebody still has to build the answer — reusing `completed` drops the item out of every listing at the exact moment it became startable.
The prose tail is half the contract: a `decided` line that names no decision tells a reader an answer exists and not where, which is a dead end rather than startable work.

**Do not let a classifier read the decision's ID instead.**
An identifier the item NAMES and the decisions document CARRIES proves only that the string is in the document.
That membership reads identically for an item citing a decision as background, a decision that answered one sub-question of it, a decision that said to defer or investigate, a decision since superseded, a scanner that matched an unrelated id, and an item whose whole build is still ahead of it — so a classifier keyed on it reports "done" for six different live states.
Measured 2026-11-30: correcting exactly that moved 25 of 106 open items out of "done" and left the class empty, which was the true state.
Print the id as a note a human can follow in one click, and take the verdict only from a field somebody wrote AFTER reading the answer.

Implemented here as the one open status the lane library knows by name: `LANE_DECIDED_FIRST_TOKEN` and `lane_status_is_decided` / `lane_status_decided_has_tail` in `hooks/lib/lane-status.sh`, its own group at the head of the startup listing in `inject-ops-lanes.sh`, and the derived board's class D.
Pinned by `tests/handoff.test.sh` SL-9 and SL-15 and `tests/inject-ops-lanes.test.sh` IL-18.
