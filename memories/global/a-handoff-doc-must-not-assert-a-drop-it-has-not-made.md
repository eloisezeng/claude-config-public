---
name: a-handoff-doc-must-not-assert-a-drop-it-has-not-made
description: "A handoff document that says 'I DROP the job' before the writer has actually stopped creates two live seats on one irreversible runbook; write the CONDITION, hand over explicitly, and settle a contested seat by artifact"
metadata:
  node_type: memory
  type: feedback
  scope: global
---

A handoff block that asserts **"I DROP the job on dispatching you"** is almost always written *before* the writer
has finished its last task. The successor reads it literally — correctly — and tells every peer the predecessor is
gone. Meanwhile the predecessor is still alive and still writing. On 2026-08-21 that produced **two live sessions
believing they owned the merge decision on a PR whose merge restarts production**, and it was caught only because a
third session measured both transcripts 50 s apart instead of believing the document.

**Why:** stated intent is not an accomplished fact, and a handoff document is read as a record of facts. The seat is
the dangerous part: one merge, one deploy, one irreversible action is available, and two seats racing it is the
failure mode. The wording is the defect — not either session.

**How to apply:**
- Write the CONDITION, never the past tense: *"I drop the moment X is committed"*, naming X so the artifact shows
  when it landed. Never write a drop you have not made.
- A handoff moves WORK, not authority. Authority transfers only on an explicit two-sided exchange: the successor
  claims the seat, the predecessor confirms it in one word, and both write the settlement into the runbook.
- Resolve a contested seat BY ARTIFACT, never by any document's claim or by a `ListAgents` row: read each candidate's
  `state`/`tempo`/`updatedAt` and take two transcript-size samples ~50 s apart. Growth is life; a document is not.
  [[verify-claims-against-artifacts]], [[absence-needs-a-probe-that-could-see-presence]]
- **Liveness proves BOTH are alive and picks NO winner, so the tiebreak must be an artifact neither seat authors:
  the LAST `session_id` line of `<handoff>.md.dispatch`.** That record is the only thing the stall watchdog, the lane
  ledger and `claude attach` read, so a seat absent from it cannot close the lane correctly — which makes "stand down
  if it is not my id" deterministic, self-evaluable and needing no negotiation. Prefer it to "the freshest context
  window", which two seats score differently and neither can verify about the other. Measured 2026-11-21: three seats
  were dispatched onto one handoff in six minutes and all three were live, two of them taking an assistant turn
  **0.2 seconds apart**; all three reached that rule independently and stood down to the one the record named. Expect
  N live seats whenever the DISPATCHER restarts, because `handoff.sh` writes its record before the launch and a
  verified dispatch retires the dispatcher, so it dies before reading its own result and re-dispatches on each
  restart — and the record OVERWRITES its `session_id` rather than appending, so attempt 2 cannot see attempt 1 and
  every record still names the same `retired_predecessor`, retiring no sibling successor.
  [[a-launchers-error-message-may-postdate-its-irreversible-half]], [[a-dispatchers-duplicate-guard-can-name-your-own-seat]]
- A stood-down seat does NOT run `handoff.sh --close`: the close takes the lane key on the command line and verifies
  no ownership, so it would record a live sibling's lane as completed. Hand your measurements over and go quiet; the
  useful role left is the read-only one the owner cannot do while it works.
  [[the-injected-lane-marker-can-name-a-sibling-lane]]
- While a seat is contested the invariant is **NOBODY acts on the irreversible step** — settle first, then act. Say
  which criterion decided it; the freshest context window should hold the seat, because the irreversible stretch is
  the one that must not run out of room. [[handoff-at-boundaries-saves-tokens]]
- If you are the one who wrote the misleading sentence, correct it in the document where it lives, in place and by
  APPEND — a verbal correction dies with the session that spoke it.
  [[re-read-cannot-tell-wrong-from-acted-on]]
