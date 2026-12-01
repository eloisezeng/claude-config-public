---
name: a-guard-released-on-settlement-wedges-on-a-deadline-less-request
description: A concurrency guard released in a `finally` is only as reliable as its request's deadline — a request that never settles wedges the feature for the session, and the fix belongs at the producer, not at the guard.
metadata:
  type: feedback
scope: global
---

A one-at-a-time guard whose release is bound to a promise's SETTLEMENT (`try { … } finally { flag = false }`) looks total and is not.
The `finally` covers a throw and a rejection, which is what makes it read as complete in review; what it cannot cover is a promise that never settles AT ALL.
A `fetch` with no `AbortController` and no deadline is exactly that, so a response that never arrives leaves the flag set for the rest of the session and every later press is refused by a guard that will never lift.

**Why:** the refusal is the correct remedy for an overlapping pair, so the guard is right and the wedge still ships behind it.
Nothing in the diff names the hole: the test that exercises the "lost answer" case usually settles the promise (a `loseHeld`-style helper rejects it), so the `finally` runs and the row is green, while the genuinely-never-settling case has no row because the product owns no deadline to drive one.

**How to apply:** census every such flag before calling the class closed — one guard is rarely the only one, and the sibling usually wedges something worse (measured: two flags in one module, the reported one wedging a first-run question and the unreported one wedging the whole autosave mirror).
Fix it at the PRODUCER, the one place a request is built, so no interior site needs a check: one deadline covers every flag whose request passes through it, and it needs ONE constant rather than one per reader.
Map the expiry onto the failure value the callers ALREADY handle rather than widening the set — in an untyped language there is no compiler census, so a new `'timeout'` member silently changes behaviour at every `=== 'network'` reader, and "the request did not answer" is what the existing value already means.
Where the deadline must be configurable, CLAMP it, because a knob that reads `null` or `0` as "no limit" reopens the wedge through the config surface after the code closed it — `[[a-validated-write-surface-has-an-unvalidated-sibling]]`.
Distinct from `[[a-resource-freed-only-on-the-success-path-hangs-on-failure]]`, where the release site is simply in the wrong place: here the release site is correct and the request is what never ends.
