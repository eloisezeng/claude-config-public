---
name: an-empty-read-through-an-opaque-channel-excludes-branches-it-cannot-see
description: "An empty reading taken through a channel your code cannot see into (a CLOSED shadow root, a cross-origin frame, an opaque handle) is a measurement of the BARRIER, so it reads identically for every state behind it — the costly half is not the failed assertion but the diagnostic EXCLUSION it licenses in prose, so prove the channel readable with a positive control before any branch is ruled out by its silence"
metadata:
  node_type: memory
  type: feedback
  scope: global
---

An assertion reading a value the environment makes structurally unavailable returns the same empty answer for every state behind the barrier, so it can never pass and its reading can never discriminate.

The instance.
A browser spec asserted `document.querySelector("your-extension-project-pill")?.shadowRoot?.textContent` contained "extfied".
`makeHost` attaches `{ mode: "closed" }`, so `host.shadowRoot` is `null` from page script whether the control says "extfied", says nothing, or was never drawn: measured on the real page, the host WAS there (`hosts: ["your-extension-project-filter-bar","your-extension-project-no-match","your-extension-project-hover-card","your-extension-project-pill"]`) with `shadowRoot === null`.
The assertion was unsatisfiable from the day it was written.

The expensive half is the EXCLUSION, not the red.
A predecessor read the same two closed roots, found them empty, wrote "no notice is drawn, which rules out the `check failed twice` and `repair failed` branches, both of which call `showNotice`", and handed that narrowing forward as a measured fact.
Every branch it excluded was still live; the unit suite later showed the code taking one of them (`["apply", "showNotice"]`).
A failed assertion is loud and gets fixed; an exclusion written into prose is quoted by the next three sessions.

What to do.
Before any claim resting on an empty reading, run the positive control the barrier makes available: assert what the opaque channel's OWN container shows (the host element's presence in the page's DOM, the frame's `src`, the handle's identity), and assert the UNREADABILITY beside it (`shadowRoot !== null` is `false`), so the reasoning reddens if the barrier ever opens rather than living in a comment.
Then move the claim about CONTENT to the one place that can see inside — here a harness running in the content script's own isolated world, reaching the roots through a test-only accessor — and say in the spec which claim lives where.
Never let a reading that cannot see presence rule a branch out: see [[absence-needs-a-probe-that-could-see-presence]], of which this is the encapsulation case, and [[a-test-environments-parser-deletes-the-property-you-assert]], which is the same empty read produced by a parser instead of a boundary.
