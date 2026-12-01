---
name: an-empty-inlet-is-not-licence-to-lower-a-gate
description: When a verification gate's subject has disappeared, the gate becomes risk-free to open and that is the trap — opening it spends the one observation the gate existed to buy, on an event nobody will be watching
scope: global
metadata:
  type: feedback
---

A gate that says "do not switch X on until you have OBSERVED Y on a real subject" can reach a state
where no subject exists. Then switching X on is measurably risk-free: nothing can flow, so nothing
can go wrong, and every check you can run comes back clean.

**That is the trap, not the licence.** The gate's value is the observation, and the observation can
only happen on the subject's NEXT arrival. Opening the gate first means that arrival verifies itself
with nobody watching — which is exactly the event the gate existed to put a human in front of. The
risk did not go away; it moved to a moment you will not be present for, and you spent the gate to
get there.

Measured 2026-11-23. A rule listing newly bought `.com` names at a marketplace was held behind a
verification writer. The writer shipped, deployed and held its credential. Then the inlet turned out
to be EMPTY: zero names in the status the inlet requires, and zero on the nameservers the writer
requires. Turning the rule on would have routed nothing. The reading "risk-free, therefore proceed"
was wrong, and a peer's reading was right: the next purchase would have verified itself unobserved.

**How to apply.** When you find a gate's subject absent, say the gate has moved from
BLOCKED-ON-WORK to BLOCKED-ON-AN-EVENT, and name the event. That is a complete outcome and should be
reported as one — "live and dark, waiting for a subject" — never as a verification still pending or
as an unfinished task. Do everything the event does not depend on (ship, deploy, set the credential,
prove the mechanism's refusals), then stop at the event.

Two corollaries that fall out of the same shape:

- **An empty inlet is itself the finding**, and it is invisible from the flag — `[[measure-a-lanes-inlet-not-its-enable-flag]]`. Measure the inlet's row count, and settle whether anything can refill it by grepping the ASSIGNMENT that writes the inlet's own predicate, not the route that reads it. If every writer is an acquisition path, only a new acquisition refills it.
- **Do not stretch a neighbouring authorisation to manufacture a subject.** Where the permission for the side effect is tied to a specific approval ("approving the card IS permission for that one record"), driving the mechanism by hand against an arbitrary subject is outside it. Say so and leave it undone rather than inventing an authorisation — `[[a-gate-may-not-read-its-verdict-from-the-gated-party]]`.
