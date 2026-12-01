---
name: deleting-a-vm-sandbox-property-leaves-it-visible-inside
description: delete on a node vm contextified sandbox object returns true and reads as gone from outside while code inside the context still sees the old value, so a test taking a global away must assign undefined
metadata:
  type: reference
scope: global
---

Node's `vm` hands back the sandbox object you passed to `vm.createContext`, and reads through it
look authoritative — a global the code inside wrote is there, and assigning through it reaches the
inside. `delete` does not. Measured on node v24.20.0:

```js
const sandbox = {}; const ctx = vm.createContext(sandbox);
vm.runInContext('globalThis.x = "a";', ctx);
delete ctx.x;                                  // returns true
ctx.x;                                         // undefined
vm.runInContext('typeof globalThis.x', ctx);    // "string"  <-- still there
ctx.y = undefined;                              // this DOES reach the inside
```

So a test that takes a global AWAY from the code under test — the state "an older build left a
handle and no stamp", "this page was never visited", "the feature was never installed" — gets the
OPPOSITE of what it asked for if it spells the removal as `delete`: the probe reads absent from the
test's side, the subject still sees the value, and the row passes or fails for a reason that has
nothing to do with the rule. **Assign `undefined`** and say in a comment why, because `delete` is
what anyone will reach for first. A test harness exposing the context should give absence its own
helper rather than leave each row to spell it.

The general shape is [[a-permissive-stub-more-permissive-than-the-real-api-hides-a-class]] turned
around: here the HARNESS's view and the SUBJECT's view of one object disagree, so confirm a
precondition by reading it the way the subject reads it — `vm.runInContext('typeof globalThis.x',
ctx)` — not through the handle you set it with.
