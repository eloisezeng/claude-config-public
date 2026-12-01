---
name: a-queue-items-done-check-may-already-pass
description: Run a queued item's done-check BEFORE dispatching a seat for it — one that already passes names work a sibling landed, which no lane and no census can see.
scope: global
metadata:
  type: feedback
---

Write each queued work item's done-check before you dispatch the seat, and RUN it as a control: it must answer "not
done yet" today. One that already passes names an item that needs no seat.

**Why.** A census, a backlog and a lane are all records of what somebody measured ONCE. A sibling session that lands
the item's work afterwards changes the tree and nothing else: no lane line moves, no census row updates, and the item
keeps reading as open work held behind whatever it was held behind. The done-check is the only artifact in the chain
that reads the TREE, so running it early is the cheapest possible census of what is already finished — and it costs one
command against a seat's whole arc.

Measured 2026-12-01 on the your-extension-project wave-3 queue. The user ordered six held groups `G1a, G1b, G2, G4, G5, G15`, one at a
time. I wrote G15's done-check as "the fixture no longer names the real third-party page", ran it as a control expecting
exit 1, and it exited 0: `extension/test/support/fakes.ts:58` already read
`SITE_URL = "https://nine-dishes.not-a-real-restaurant.invalid/order"` with zero `menufy` occurrences in the file, and
`git log -1 -S` on both strings named one commit either way — `418c58b`, landed 2026-11-30, the same day the lane was
opened. The census had been read seventeen hours later and still listed the group as held. The control turned a
six-group queue into five and saved a whole seat's arc.

**Two halves that are easy to get wrong.**

Control it in BOTH directions before you trust either answer. An already-passing check and a check whose shape cannot
pass are indistinguishable from a single run, and the second one blocks the close for ever
(`[[a-guard-must-be-satisfiable-not-just-failable]]`). Prove the passing side on a base far enough back that every row
moves — the repository's root commit works.

A done-check whose base is "now" is satisfied by any in-flight merge, not by the queue's own work. Pin the base at the
moment the queue's blocker lands, write that sha to a file the build seats do not author, and state the bound out loud:
a seat outside the queue touching one of a group's files also satisfies that group's row, so the handoff's progress
section is what names the author.

**When the check already passes, narrow the lane, do not close it.** The lane usually carries a residual the landed
work did not discharge, and closing it retires that too (`[[closing-a-lane-can-retire-an-open-decision]]`). Rewrite its
`objective:` to the residual, record the measurement with its commands, and leave `status: open`.

Related: `[[an-inherited-environment-fact-is-a-stale-measurement]]`,
`[[a-declared-gate-command-may-never-have-been-run]]`, `[[verify-claims-against-artifacts]]`,
`[[absence-needs-a-probe-that-could-see-presence]]`.
