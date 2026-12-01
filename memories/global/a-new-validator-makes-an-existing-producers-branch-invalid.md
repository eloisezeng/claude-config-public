---
name: a-new-validator-makes-an-existing-producers-branch-invalid
description: "Landing a row/output validator retires every EXISTING producer branch that cannot satisfy it, and the fix is to NARROW that producer's parameter type rather than add a throw — a branch with no production caller is one a run-time check can never fire on, so only the compiler enumerates it"
metadata:
  node_type: memory
  type: feedback
  scope: global
---

When you add a validator that refuses an output shape — a required column on a state, a mandatory field on an event, a non-null invariant on a record — you have not only added a check. You have also silently invalidated every existing branch that produces that shape without the new part. Those branches still compile, still pass review, and still have tests driving them, so the diff shows a new guard and nothing about the producers it just retired. The suite tells you, as a batch of failures in tests whose titles describe the behaviour you just made illegal.

Resolve it by NARROWING the producer's parameter type to exclude the moves it may no longer make, and re-point each reddened call site at whichever function now owns that move. Prefer the type over a `throw` by asking one question first: **how many production callers reach the invalid branch?** If the answer is zero, a run-time check fires on no production path at all and only guards against a future caller — which is exactly the case a type closes and an `assert` does not. The narrowing is also the census: every caller fails at once, in CI, rather than one at a time in whatever order they run.

**Why:** measured 2026-11-30 on your-extension-project's T5 (`server/src/delivery.ts`). Landing section 4's "`answer` is required on a `done` row" clause made `advance`'s acknowledgement branch a producer of a row the server itself refuses, because that branch writes no answer. `advance` had **exactly one production caller**, and it passes only the asking event, so the hole was reachable from a future caller alone. Narrowing its `moment` parameter to `AskEvent` (`DeliveryEvent` with `event` fixed to `"a browser asks"`) named **all seven call sites at once**; each was re-pointed at `settleCommand`, the only writer that carries the answer, or at the shared state rule where the case's subject was the rule's own refusals. The branch's own no-named-reason guard MOVED to `settleCommand` rather than being deleted, because that function is now the sole writer of the state the guard protects.

Two traps in the same change. The plan said "`advance` keeps its existing meaning", which reads as forbidding the narrowing; it is about `advance` not acquiring the new write, and it cannot also mean keeping a branch that emits an invalid artifact — say which reading you took, in writing. A sweep over the full event vocabulary cannot go through one narrowed function any more, so route each member to the function that OWNS it rather than deleting the sweep: the coverage is then unchanged and runs through the real production writer for each event.

