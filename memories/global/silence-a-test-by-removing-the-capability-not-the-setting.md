---
name: silence-a-test-by-removing-the-capability-not-the-setting
description: To make a test run quiet, inert or deterministic, delete the PLATFORM CAPABILITY beneath the app, never set the app's own preference — a preference is product state other tests assert, so flipping it reddens them and a re-recorded baseline then stops guarding the state that ships
scope: global
metadata:
  type: feedback
---

When a suite must be made quiet, still, or otherwise free of an ambient effect — no audio, no
animation, no notification prompt, no geolocation — there are two levers that look equivalent and
are not.

**The capability lever** removes the browser or platform API the feature is built on, in an init
script that runs before the app's first script. Well-written feature code already treats an absent
API as a designed no-op, and that branch is usually already unit-tested, so deleting the
constructor silences the feature and moves no label and no pixel.

**The setting lever** writes the app's own preference — the stored key the user's own toggle
writes. That is the costly one, and it does not look costly: it reads as "the same thing, one line
shorter".

**Why:** an app's preference is PRODUCT STATE, and product state is what the rest of the suite
asserts. The control that toggles it is named for the action it offers next, so its accessible name
INVERTS with the setting, and its icon moves to the other sprite frame. Every locator that finds
that control by name then matches nothing and burns its whole timeout, and every reference
screenshot of a screen containing it differs by a few dozen pixels.

Measured 2026-11-20: seeding one such preference key across every test context reddened eight
tests in four families — two of them in ALL THREE browser engines, as 120-second
`locator.evaluate` timeouts on a name that no longer existed, plus a forced-colours check and one
image baseline 53 pixels different — and the pre-deploy gate refused, so nothing shipped. Failing
in every engine at once is the tell that this is not load; a load flake does not do that.

**Do not repair it by re-recording the baseline.** A first-run reference picture exists to guard
the appearance a real arriving user sees, and a real user arrives with the preference UNSET. A
baseline re-recorded in the test-only state stops guarding the state that ships, which is worse

**How to apply.** Name the API the feature reads, confirm in the code that its absence is a
designed no-op and that a test pins that branch, then delete it in a per-context init script.
Expect the capability lever to be INCOMPLETE where the harness offers no config-level init script:
it then covers only contexts your own helper builds, so state that coverage gap in the helper, in
the config and in the guard rather than implying the problem is closed — and prove the script
ARRIVES with a test that reads the API back as absent, armed against a context built without it,
since the engine that most needs it may report the API absent for its own reasons
(`[[absence-needs-a-probe-that-could-see-presence]]`). Launch-level flags, where the engine has
them, are a second belt and never a substitute: they cover one engine each.
