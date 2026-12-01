---
name: a-url-oracle-cannot-see-a-client-router-defect
description: Waiting on the address bar to prove a client-side navigation landed measures the router's bookkeeping and not the page; wait on the view's own rendered body, and expect the paced regime rather than a hammer to reproduce it
metadata:
  type: feedback
  scope: global
---
A browser test that proves a navigation by waiting for the address to change is measuring the
router's bookkeeping, not what the person sees. Wait on a body-level marker the destination view
alone renders — a column header, a heading — and scope it away from the navigation chrome, because a
marker the nav also matches is satisfied by the very failure you are hunting.

**Why:** two independent failure modes both make a URL oracle lie, and they lie in opposite
directions. A client router can write the address and update `aria-current` and then never render
the body, so the page looks switched and the oracle says it succeeded. And Next's App Router writes
the address from a `useInsertionEffect`, which Playwright's `waitForURL` does not reliably observe,
so the oracle reports a failure the product did not have. In the same state `waitForFunction` timed
out while its own predicate re-read as already true, although `page.evaluate` still answered —
so no Playwright wait could be trusted there at all, while a product-level assertion over the DOM
could.

**How to apply:** three rules, each measured on one defect (an Outreach sub-tab click that showed
nothing 2.0% of the time).

1. Assert the RENDERED VIEW. A capture at failure time showing the address and `aria-current`
   already correct is not a passing click — it is the signature of this class, and it contains the
   refutation of a URL oracle if you read it.
2. PACE the clicks. At full speed each click supersedes a navigation still in flight, the router's
   discarded-action path runs constantly and nothing ends up broken: 800 unpaced clicks gave zero
   failures where 400 clicks with a 150 ms gap gave eight. A person is always in the paced regime,
   so an unpaced walk measures a regime nobody is in.
3. Prefer a DETERMINISTIC mechanism assertion to a rate wherever the fix has one. Where the fix was
   to use plain `<a>` elements instead of `next/link`, stamping a value on `window` and requiring it
   to be gone after the click catches a revert every time in under a second, while the rate walk
   catches it five times in six.

A fix of this shape also needs its cheaper alternatives measured rather than argued:
`prefetch={false}` gave 5 failures per 400 against the default's 8, which is noise, and
`experimental.staleTimes` and `experimental.clientSegmentCache` both left it in place — the last of
those replaces the whole navigate implementation, which is what licensed taking the client router
out of those links entirely for about a tenth of a second per switch.

See also [[an-intermittent-failure-is-a-rate-not-an-environment]], [[a-mention-is-not-a-property]]
and [[a-new-detectors-first-run-measures-the-detector]].
