---
name: a-demo-that-cannot-run-still-measures-the-product
description: Run the whole user path against the REAL subject even when you expect it to stop early — the stopping points name the missing pieces, and the measurements that pay are the ones no fixture could have given
metadata:
  type: feedback
scope: global
---

A first end-to-end demonstration is a MEASUREMENT, so run it even when you discover in the first ten minutes that it cannot complete.
Where it stops names the missing piece, and each stop is a finding with a reproduction attached.

The measurements worth the session are the ones taken against the REAL subject, because a fixture cannot disagree with itself.
Two classes showed up, and both are invisible from inside the repository:

**A fixture can NAME a real subject while describing an invented one.**
A test support file held `SITE_URL = "https://<the real demo restaurant>"` and shipped a Template and a Site Map for it.
Counted on the live page — light DOM and all 248 open shadow roots — its required `item` part matched 0, its required `price` part matched 0, and only `name` matched (154).
Every test using that fixture was green against a layout that does not exist, and nothing in the file said so.
So: before trusting any fixture that names a live URL, COUNT its selectors against that URL. The fix is a decision (re-point it, or say in the file that the URL is a label), never a quiet edit.

**An inherited environment fact goes stale in the direction that reopens work.**
The repo's one end-to-end spec recorded, as settled, that the product could never be shown drawing on a real site, because its host permission was optional and needed a prompt nothing could answer.
Asking the extension itself — `chrome.permissions.getAll()` — showed the permission already granted, because the manifest had since moved it to required.
That one call reopened the most visible surface the suite had written off. See [[an-inherited-environment-fact-is-a-stale-measurement]].

Two shapes to carry forward.
A library whose only injection site is its own test fixture has no caller: `grep` the injected parameter across the tree excluding `test/`, and if the only hits are the declaration itself, nothing can run it.
And a handler written `thing?.doIt(); return null;` answers identically whether it acted or the optional chain swallowed it, so the one observable a caller has cannot adjudicate — which is what turns a drawing bug into an unmeasurable one. See [[absence-needs-a-probe-that-could-see-presence]].
