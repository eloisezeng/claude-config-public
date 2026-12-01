---
name: making-a-resource-single-holder-does-not-make-its-use-single-flight
description: A fix that reduces a racing resource to ONE holder closes the race between CONTEXTS and leaves the race between CALLS whole — ask what the one holder does when two of its own callers arrive together, and expect the platform's single-instance guarantee to be quoted at you as if it answered that
metadata:
  type: feedback
  scope: global
---

When a defect is "two parties did the thing that may only happen once", the obvious remedy is to make one party the only one who may do it.
That remedy is usually right and it is usually HALF the fix, because it answers "who may" and says nothing about "how often".
The remaining race is inside the surviving holder, between two of its own callers, and it is invisible in exactly the way the first race was visible: there is no second party to point at.

The tell is a platform guarantee doing work it cannot do.
"Manifest V3 runs at most one service worker at a time", "there is only one process", "the lock is held by one writer" are all claims about INSTANCES, and a single instance with two concurrent callers makes two calls.
A design document that cites the guarantee as the reason the race is closed has stopped one step early, and so has a test that drives the two CONTEXTS and never two calls through one of them.

Ask of any such fix: what does the one holder do when two of its own callers arrive while the precondition is still unmet?
If the answer is "each reads the state and proceeds", the race is whole.
The repair is a single-flight gate per holder — one nullable in-flight promise, taken by the first caller to find the precondition unmet, awaited by every other, and cleared in a `finally` so a FAILED attempt does not wedge the holder for ever.

Three things are easy to get wrong in that gate, and each has its own mutant worth arming:

- The gate must wrap the whole sequence that establishes the precondition, not just the request. A gate released when the request settles lets a waiter read the state before the WRITE has landed and start a second one, which is the original defect with a smaller window.
- It must clear on SETTLE, not on success, or one failure wedges every later call. The mutant for this one HANGS the test file rather than failing it, so the row pinning it needs an explicit timeout ceiling, far above the happy path's real duration, to fail by name instead of by the runner's opaque kill.
- A per-instance gate cannot serialise two instances. Whatever test covered the two-party race is still about a real race and must be KEPT, with its comment narrowed to say which race it is now about; deleting it as superseded retires the only coverage of the half the gate cannot speak for.

Both halves ship in the same change, because neither closes the defect alone, and the decision record says so in both directions: one holder cannot serialise one holder's own concurrent calls, and a per-instance promise cannot serialise two holders.

Measured in your-extension-project, 2026-11-28: the servers mint an installation identifier for every call carrying no identity, the settings page and the service worker each built a wire client, and making the worker the only holder left `createWireClient` reading the identity and sending independently per call — so one worker's two concurrent calls still earned two identifiers and orphaned one.
