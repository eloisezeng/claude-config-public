---
name: a-parked-lanes-premises-decay-toward-reachable
description: A lane parked because "the capability does not exist" rests on several premises that decay toward reachability, so re-measure each one — the conclusion can stay true while the distance to harm collapses
metadata:
  type: feedback
scope: global
---

A lane is often parked with a conclusion ("there is no write path, so a gate here would have no
reachable input") resting on a LIST of premises, each independently true when it was written. The
premises are claims about what the product cannot yet do, and ordinary feature work reverses them one
at a time, for reasons that have nothing to do with this lane. Nothing re-reads the lane when that
happens.

So the conclusion survives on the LAST premise standing, and the lane's text still presents it as one
of several — which is exactly backwards for deciding when to act.

Measured 2026-11-30 on a parked your-extension-project lane whose three premises were "no outbound fetch but your-extension-project's own
servers", "a Template cannot run author code: the probe answers false always and the manifest asks for
no `userScripts` permission", and "`destinationsAllowed` has no production caller". Re-measuring found
the second premise reversed: an unrelated requirement had added the permission to the manifest and
wired the probe through the service worker, the Settings page and the setup flow, so the probe can now
answer true and only the person's own Chrome switch and a missing `chrome.userScripts.register` call
remain. The lane's conclusion was still correct and nothing was owed that day, but the DISTANCE had
gone from "the capability does not exist" to one call.

When you inherit a parked lane, re-measure every premise separately and record each as still-true or
stale with the command that settled it, then say which single premise the parking now rests on: that
premise names the change that makes the work due, and it is the thing to watch for. Keep the status
out of the plain `open` spelling only to the extent your ledger's own vocabulary allows — `blocked`
keeps it in the open set, which is right, because the work is still owed.
