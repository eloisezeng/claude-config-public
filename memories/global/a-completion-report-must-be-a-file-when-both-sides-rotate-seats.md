---
name: a-completion-report-must-be-a-file-when-both-sides-rotate-seats
description: where a seat must wait for another seat's "I am finished", a SendMessage reaches only the seat live at send time and both sides rotate, so ask for a FILE and make it the wait predicate
metadata:
  type: feedback
scope: global
---

When your objective is gated on ANOTHER seat reporting its own work complete, a `SendMessage` is the
wrong channel and reads as if it were the right one, because the send succeeds.

A message is delivered to the session that is live when you send it. In an ordinary fan-out the
reporting seat hands off repeatedly — each successor boots from the handoff FILE as its only context
and knows nothing of a message its predecessor received. The waiting seat rotates too. So the
request evaporates on both sides, and nothing reports that it did: you are left waiting on a report
nobody was asked for any more, which is indistinguishable from a cluster that has not finished.

Measured 2026-11-29, joining three fan-out branches to one `main`: all three clusters answered my
status question, and **two of the three handed off to a successor seat within minutes of
answering** — one of them inside the same ten minutes, which I saw only because a probe caught its
`state.json` mid-transition reading `crashed`. The seat names the brief handed me had already been
superseded before I started.

**The fix is an artifact, not a nudge.** Ask each reporting party to write one line to a path you
name:

    echo "COMPLETE <sha> <UTC> <seat>" >> <arc-dir>/COMPLETE-<subject>.txt

and put that request at the END of that party's OWN handoff file, where its successors read first,
not only in a message. Then make the existence of that file your wait predicate — read-only, no
network, controlled both ways before you trust it. It survives seat rotation on BOTH sides, so your
own successor needs no message history, only the directory listing.

Two properties make the file better than the message rather than merely equal to it: the report
becomes legible from the artifact, so a stall is visible to anyone, and the sha in it is something
you can VERIFY against `git ls-remote` instead of believing. Verify it — the line is a claim.

Keep asking the live seat as well; the message is what makes the first reply fast. It is just never
the channel the gate reads. Related: [[a-declared-gate-command-may-never-have-been-run]],
[[verify-claims-against-artifacts]], [[a-state-guard-is-a-snapshot-not-a-latch]].
