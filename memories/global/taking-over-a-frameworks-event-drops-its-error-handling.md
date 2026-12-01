---
name: taking-over-a-frameworks-event-drops-its-error-handling
description: Replacing a framework's own 'request'/'upgrade' listener moves your code outside the 500 it used to turn a throw into, so an uncaught exception now kills the process — and new URL(target, base) is NOT total over HTTP request targets, which makes GET // a one-line denial of service
metadata:
  type: feedback
  scope: global
---

Two halves of one defect, which nearly shipped in your-web-app's draining-deploy dispatcher (`R1-T3`,
2026-11-03) and which `check:code`, eslint and three review-grade wire tests all read green.

**`new URL(target, base)` is not total over what an HTTP client may send.**
Measured on node 24.20.0: the request targets `//`, `///`, `//:` and `/\\` all throw
`ERR_INVALID_URL`, while node's own HTTP parser delivers every one of them to a listener as
`req.url` — a plain `http.createServer` answered the three probed `200`.
So a listener that parses `req.url` with `new URL` has a reachable throw, and `GET //` is the
whole exploit.
Split the target by hand instead: slice at `?` and hand the tail to `URLSearchParams`, both total,
which accepted all twelve hostile targets probed.
This is the SHAPE fix, and it is what makes the bad input routable rather than merely survivable.
Related but a different mechanism: `[[a-redirect-location-has-two-surfaces]]`.

**The reason the throw was fatal rather than a 500 is the event takeover itself.**
Fastify (and Express, and Socket.IO) register their own `request` listener on the http server, and
they wrap their handler so a throw inside a route becomes a 500.
Replacing that listener to get first refusal — the correct design when a routing decision must
precede any upgrade negotiation — silently moves your code OUTSIDE that wrapper, where an uncaught
exception in an event listener ends the PROCESS.
Nothing in the diff says so, and every green test still passes.
So whenever you take over a framework's event, restore the bound yourself on **every** event you
took (`request` and `upgrade` both), answer 500 or 400, and make the report a REQUIRED dependency
wired to the real logger, so a defect stays loud instead of becoming a silent 500.

**Prove both halves separately, because the bound HIDES the shape fix.**
With the bound in place, restoring the non-total parse still answers — it answers 500.
A row asserting "the server survived" therefore passes for both, so assert the **routed** answer
instead (here: the replay header a draining machine owes ordinary traffic).
Measured: the mutant restoring `new URL` then reddened all four hostile-target rows, each reading
`expected 500 to be 200`, and the mutant removing the try/catch reddened only the bound's own
positive control — one mutant per fix, each killed by a different named row.
The control for the bound injects a dependency that throws into the unit under test rather than
widening the production boot options with a hook whose only purpose is to break production.

**An automated per-commit security review found this, and it was worth reading rather than
dismissing.**
It named the parse specifically, the claim reproduced on the first probe, and the product stake was
the exact harm the lane existed to remove.
Reproduce such a claim with a probe before acting on it, then fix it in the shape and pin it with a
mutant — `[[absence-needs-a-probe-that-could-see-presence]]`.
