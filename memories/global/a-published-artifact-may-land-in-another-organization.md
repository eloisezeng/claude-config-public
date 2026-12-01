---
name: a-published-artifact-may-land-in-another-organization
description: A publish reaches only the organization the session is signed in to at that moment, and that can change mid-session, so a link verified at publish time can be unreachable an hour later from the session that made it — read the REFUSAL, because "in another of the user's organizations" and "artifact not found" are different answers and only the second is about deletion
scope: global
metadata:
  type: feedback
---

A published link is not an address in one flat space.
**It belongs to the organization the publishing session happened to be signed in to at the instant of the call, and a long-running session's organization can change under it.**
The failure therefore lands on the LAST step, the one that confirms the work, and it accuses the artifact rather than the session — the same shape as `[[a-job-can-outlive-the-credential-it-snapshotted]]`.

**Measured 2026-11-28/29, your-extension-project, republishing the your-project mockup.**
I published the page at 20:40, read the served copy back, and verified it.
At 21:45 a background notification said the live subscription had ended because the artifact was in another of the user's organizations.
Three probes settled it:

1. The artifact listing returned 6 artifacts and did not name mine. **That proved nothing**: the listing's own footnote says cross-organization artifacts are not listed, so it cannot see presence for one, and its silence is not absence. The predecessor's own deletion proof had rested partly on this same probe.
2. A files listing of my link answered *"this Artifact is in another of the user's organizations, or one they are no longer part of"*.
3. The same probe on the older link answered *"artifact not found — it may have been deleted, or it has not been shared with you"*.

Probes 2 and 3 are DIFFERENT strings, so the tool does distinguish the two cases, which is what let the predecessor's deletion reading stand rather than being overturned.
The remedy was a second publish of the same bytes from a FRESH path — passing the same `file_path` again would have tried to update the unreachable artifact — giving a link that then appeared in the listing beside the user's other recent pages, which is the signal that it landed in the organization she actually works in.

**How to apply**
- After publishing something a person will open later, confirm the link appears in their own artifact listing, not merely that the publish returned a URL. A link absent from their gallery is a link in some other organization.
- Read the refusal string before concluding anything. Treat "another organization" as a reachability fact and "not found" as the only answer that admits deletion, and quote whichever you got — `[[read-the-tool-error-before-routing-around]]`.
- Never use a listing as an absence proof when the listing documents a population it cannot see. Name the hole in the probe, or use one that could see presence — `[[absence-needs-a-probe-that-could-see-presence]]`.
- To force a NEW artifact rather than an update, publish from a different file path: the same `file_path` in one conversation republishes the artifact it first created, which fails when that artifact is unreachable.
- A copy stranded in another organization is work only the user can reach. Write it as its own lane rather than leaving it in a report — `[[ops-lane-ledger]]`.
