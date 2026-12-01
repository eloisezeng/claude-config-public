---
name: jsdom-keeps-one-history-stack-per-test-file
description: jsdom shares one history stack across every test in a file and cleanup() does not unwind it, so a history-negative row passes for the wrong reason
metadata:
  type: reference
scope: global
---

In jsdom, the `window.history` stack is shared by every test in a FILE, and Testing Library's
`cleanup()` does not unwind it. A `beforeEach` doing `history.replaceState(null, "", "/")` rewrites
only the CURRENT entry, so entries an earlier test pushed — with their state objects — are still
underneath.

A row asserting that `history.back()` does NOT trigger something therefore pops onto an earlier
row's entry and fails, or worse passes for a reason it does not name. Make such a row's premise
true itself: `pushState` one fresh entry whose state `beforeEach` has already nulled, then `back()`
pops to exactly that known entry.

Second measured fact, from the same session: `history.back()` is QUEUED. At a zero-delay turn
(`setTimeout(…, 0)`) neither `history.state` nor the `popstate` event has moved; both have by the
next turn. Do not sleep a constant for it — wait on the EVENT
(`addEventListener("popstate", resolve, { once: true })`), which makes the positive rows
timing-insensitive, and keep a wall-clock ceiling only for the rows where no event is coming,
stating that it bounds an ABSENCE rather than sizing a wait.
Related: [[a-test-environments-parser-deletes-the-property-you-assert]] — an observed empty or
unmoved value is a claim about the ENVIRONMENT first.
