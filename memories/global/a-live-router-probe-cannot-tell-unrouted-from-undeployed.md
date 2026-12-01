---
name: a-live-router-probe-cannot-tell-unrouted-from-undeployed
description: A deploy check that probes a live URL reads 404 as "not deployed", but an HTTP router answers 404 for any path its own table does not name — so derive the probe from the route table and witness the table with a method-mismatch 405, which needs no configuration
scope: global
metadata:
  type: feedback
---

A live-artifact check's 404 is TWO facts, and the check cannot tell them apart: the deployment is absent, or the PATH was never a route.
The second one makes the check unsatisfiable rather than failing, so it reads as unfinished work for ever and the repair gets reached for as `--no-done-check`.

Measured 2026-11-28 on your-university-scheduler, minutes after the merge that first deployed its worker: `GET /api/v1/health` answered **200** while `GET /api/v1/account` answered **404**, and the done-check called that second 404 "the API router is ABSENT".
`worker/index.js`'s `API_ROUTES` table holds exactly `GET /health`, `POST /signin`, `POST /signin/consume`, `GET|PUT /plan`, `POST /account/initialize` and `DELETE /session`; `/account` is not among them, and the router answers 404 for every path with no entry.
A perfect deploy could never have satisfied that check.

**Derive the probe from the route table, never from the feature's name.** `/api/v1/account` reads like the account API's endpoint and is nothing of the kind.

**The configuration-free witness of a router is a METHOD MISMATCH, not a success.** `GET` on a POST-only route answered `405` with `allow: POST`, which only the route table can produce — an asset fall-through answers 404 — and it needs no database, no secret and no session.
Pair it with a CONTROL that an unrouted path inside the same namespace answers 404, or a host that 405s indiscriminately satisfies the check.
That control passes by construction on a host with no API at all (an unrouted path there really is 404), so it carries no verdict of its own and the substantive probes must both fail there; run all three sides before trusting the check.

**Repairing one check can DELETE its sibling, and the done-check will then pass without it.** The repair above replaced the span from the old probe's path assignment to the end of the live section, and the DEPLOY WITNESS sat inside that span, between the assignment and the probe being replaced.
The whole check then exited 0 having never read the live health endpoint, which is a fail-open wearing a green tick.
Bound a span replacement by what you are replacing, not by a neighbour's landmark, and count the checks either side; the mechanical tell here was a variable still assigned and never read again (`HEALTH_PATH`, 1 occurrence).

**State what each accepted status proves, and no more.** The same check called `200` or `401` "present and bound to a database", and the 401 came from a session gate standing in FRONT of the database: it proves the router and says nothing about the binding.
Related: [[a-registry-404-right-after-a-push-is-two-facts]] · [[a-deploy-witness-over-http-measures-the-login-boundary]] · [[a-guard-must-be-satisfiable-not-just-failable]] · [[watch-the-run-you-triggered]]
