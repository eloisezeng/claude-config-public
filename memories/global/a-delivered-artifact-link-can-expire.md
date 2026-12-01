---
name: a-delivered-artifact-link-can-expire
description: An artifact link already reported to a human can stop resolving, and "artifact not found" is equally consistent with this seat's own access having lapsed — prove which with a LISTING, then hunt the same content at a new id before reporting anything lost
scope: global
metadata:
  type: feedback
---

A report naming a published artifact link is a PREDICTION that the link still resolves when she opens it, and that prediction can expire after the report is written.
Measured 2026-11-28/29: I published version 10 of a mockup, verified the served copy line by line against the branch file, reported the link to the user, and about ten hours later a watch-lifecycle notification said the watch had ended — "no such artifact for this account (it was deleted, or it has not been shared with the user)" — and a direct read of the page returned the same error.

**Why:** that error names the SUBJECT while being equally consistent with this seat's own credential having lapsed over a long gap, which is the class where a job's LAST step is the one that fails and accuses the subject rather than itself.
The tool's own wording pushes the wrong way in both directions at once, ending "check that Claude Code is signed in to the invited account".
A seat that believes the subject is gone reports lost work; a seat that believes its own access lapsed reports nothing at all. Neither has been measured.
A watch-lifecycle message is a claim about the WATCH's lookup, never a verdict about the page — and a watch that never confirmed it connected has told you nothing when it ends.

**How to apply:** run `Artifact action: "list"` FIRST, because it is the control that can see presence.
A listing that returns the account's other artifacts proves the credential, and only then is the absence real.
Then read the listing for the same TITLE at another id and settle loss by BYTES, not by inference: mine came back at a new link, 153,176 bytes, sha256 identical, `cmp` exit 0 against the served copy I had already verified, three differing lines against the branch file (the publisher's own wrapper) and every round marker present — the content never moved, only the address.
Expect a sibling seat to have already owned the repair: check `git log` on the branch, where mine had republished at a new id, recorded the live link in the repo so the next session reads it first, and deliberately LEFT the closed rounds' records naming the old id because each is true about the round it describes.
Do not rewrite that adjudication and do not reopen a closed lane to redo it.
The one thing owed is the CORRECTION to the human, stated plainly and early, because a dead link is the rare correction that changes what she does.

Related: [[a-job-can-outlive-the-credential-it-snapshotted]] · [[absence-needs-a-probe-that-could-see-presence]] · [[an-artifact-republish-gates-read-is-paid-last]] · [[a-measured-absence-can-be-overtaken-by-the-seat-that-owns-it]] · [[verify-claims-against-artifacts]]
