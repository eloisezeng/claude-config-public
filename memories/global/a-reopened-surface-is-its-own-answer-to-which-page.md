---
name: a-reopened-surface-is-its-own-answer-to-which-page
description: A mount-time "which page is this about?" query answers about the surface that just opened, so a reopen test measures the panel instead of the page
metadata:
  type: feedback
scope: global
---

A surface that OPENS and then asks "which page is this about?" gets itself as the answer, whenever
the harness realizes that surface as an ordinary window or tab.

The production code is usually right. A Chrome side panel is NOT a tab, so
`chrome.tabs.query({ active: true, currentWindow: true })` from the panel's own page correctly
answers with the page the person is looking at. In a Playwright persistent context the panel is a
tab and `context.newPage()` FOCUSES it, so the same call answers with the panel. The substitution is
the harness's, and restoring the production condition — make the real page active again between
creating the window and navigating it — is the fix, not a change to the query.

**The tell is a request that round-trips perfectly and answers emptily.** A handshake asked about
the wrong subject is not an error: the background answers truthfully that nothing happened there.
At the twenty-fourth your-extension-project extension seat this cost a round. The panel console showed no log and no
page error, which ruled out a throw; a probe posting the handshake by hand from inside the reopened
panel returned `{"turns":[]}`, which proved the protocol row and the handler both worked. Only then
was the tab identity the remaining candidate. The same environment fact had already broken that
spec's two CONTROLS one round earlier, where it surfaced as the product's own failure reply,
because a `chrome-extension://` address has no registrable domain — so the class had announced
itself once already in a different costume.

Before asserting what a reopened surface sees: name every call it makes at MOUNT that resolves "the
current page", "the active window" or "the focused document", and ask what the harness has just
focused. A sibling spec that works usually contains the correction already, applied for a different
reason — in this case `journey.spec.ts`'s `lookAtThePage` before every send — so read how the
working spec arranges the world rather than inventing a second arrangement.

Name the substitution in the spec's own docblock beside the others the harness makes, and say
whether it SUBSTITUTES away from production or RESTORES a production condition the harness broke.
Those are different claims and only the second one is free.

Related: [[a-presence-assertion-passes-on-the-apps-own-fallback]] ·
[[absence-needs-a-probe-that-could-see-presence]] · [[a-new-detectors-first-run-measures-the-detector]]
