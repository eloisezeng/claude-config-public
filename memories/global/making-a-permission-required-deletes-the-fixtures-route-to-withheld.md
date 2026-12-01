---
name: making-a-permission-required-deletes-the-fixtures-route-to-withheld
description: Promoting an optional capability to required retires every fixture that reached the not-granted state by simply not granting it, and the platform forbids the obvious repair, so the state must be reconstructed from the other side
scope: global
metadata:
  type: reference
---

A change that moves a capability from OPTIONAL to REQUIRED (a manifest permission, a config field with a default, a nullable column made `NOT NULL`) silently deletes a STATE the old fixtures reached for free: "declared but not held".
Every test that reached it by declining to grant, declining to set, or leaving the column null now measures a world where the platform supplies the value at install, so those rows go green on a surface that stopped exercising them, or red at an assertion that reads like a product regression.

The state usually still EXISTS in production, reached by a different mechanism — for a Chrome host permission, a person restricting the extension to "on click" in `chrome://extensions` WITHHOLDS a required permission exactly as a refused prompt withheld an optional one.
So the coverage is not owed a deletion; it is owed a reconstruction.

The obvious repair is to give the capability up at runtime, and the platform is likely to forbid it: `chrome.permissions.remove({ origins: ["http://*/*"] })` rejects with **"You cannot remove required permissions"** (measured 2026-11-29, Chromium 159.0.8154.6, from an extension service worker in a persistent context).
Measure that refusal rather than reasoning about it, because it decides the fixture's whole shape.

What remains is a SUBSTITUTED artifact: copy what ships and move exactly those entries back into the optional field, granting none, so the product reads the same two values the restricted person's platform hands it (the entries are declared, and the "do you hold them?" call answers false).
Assert the substitution in BOTH directions before any row runs and fail closed — the platform holds none of them, AND the artifact still DECLARES them — because without the second half the fixture also passes for an artifact that simply dropped the entries, where the behaviour under test is correctly silent and the file is green while asserting nothing.
Derive the entries from the shipped artifact (a prefix, a predicate) rather than writing them in the fixture, so one added later is withheld too instead of silently staying held.

