---
name: a-lane-close-writes-the-record-but-may-not-write-the-file
description: Closing a dispatched lane updates its RECORD and can leave the lane FILE reading open, which is the ledger's worst state, so read the close's own output and repair the front matter through the one status writer
metadata:
  type: feedback
scope: global
---

A lane has TWO homes: the dispatch record, which the close writes, and the lane or handoff FILE, whose `status:` line is what every later session is actually shown at startup.
`handoff.sh --close` writes the record and then TRIES to write the file, and it can fail at the second half while succeeding at the first — most simply when the file has no front matter at all, because a document that opens with an `#` heading gives the writer nowhere to put a `status:` line.

The result is the worst state the ledger has, and the ledger's own README says so: closed in the record, OPEN in every listing.
Finished work then appears under "nobody is doing this work", and the next session that picks it up redoes it, having no way to see that it is done.

The close REPORTS this, so the failure mode is a session that reads the exit status and not the output.
Read the close's own lines, not just its code: mine exited 0, said "the done-check passed", said "closed lane …", and in between said it had "left <file> as it was … every listing still reads this file as open work".

Repair the front matter and write the status through the ONE writer the ledger names — `hooks/lib/lane-status.sh`'s `lane_file_set_status` — rather than editing the line by hand, because that file is also the one READER of the closed-status rule and hand-editing invites a spelling it does not recognise.
Re-running `--close` does NOT fix it: that command closes only an OPEN dispatched lane, so once the record is closed it correctly refuses, and the file side is the half it can no longer write.
Verify with the library's own `lane_status_is_closed` and CONTROL it against the literal `open`, since a reader that answers "closed" to everything would pass the positive test alone.
Preserve the body: prepend the front matter and check the byte delta equals the header you added — `[[a-report-states-facts-not-confessions]]` does not license losing the record while tidying it.
