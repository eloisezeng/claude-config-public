---
name: an-e2e-dev-server-remounts-the-page-mid-test
description: An e2e suite served by a dev server loses in-flight state to Fast Refresh, because on-demand route compilation broadcasts an HMR update that REMOUNTS components — and the red names the product.
metadata:
  type: feedback
scope: global
---

An end-to-end suite served by a DEV server (`next dev`, `vite dev`, any HMR-capable server) can lose
in-flight page state to Fast Refresh with nobody editing a file: the server compiles a route ON
DEMAND the first time a test touches it, and finishing that compile broadcasts an HMR update to
EVERY page open on that server, which the client applies as a REMOUNT rather than a hot swap.

**Why:** a remount discards component state, refs and in-flight resources, and the test then fails
somewhere downstream in the PRODUCT's own vocabulary — so every reader debugs the product. Measured
on one app: a recorder went live, `[Fast Refresh] rebuilding` logged 20 ms later, a fresh mount 30 ms
after that, and the take was destroyed; the suite had carried that as a product defect across three
separate investigation lanes and several weeks, with two different suspects named in writing. The
two red signatures it produced ("never went live" and "live but nothing filed") were ONE event, seen
through a Playwright poll that either caught the 50 ms window or missed it.

**How to apply:**
- Suspect this for any e2e red that is load-sensitive, does not reproduce in isolation, and moves
  between specs run to run. The discriminating measurement is COLD versus WARM server, not parallel
  versus solo: a fresh invocation per attempt against repeated attempts on one already-compiled
  server. In that measurement the rate went from roughly two-thirds red to 0 of 5.
- MEASURE IN THE CONSUMER'S SHAPE, because a `--repeat-each` sweep measures a different thing and
  WHICH thing depends on `--workers`. A full suite runs the spec ONCE against a fresh server, so the
  statistic that predicts it is one attempt per fresh invocation. Under `--workers=1` the attempts
  are sequential, only attempt 1 is cold, and the sweep UNDER-reports — that is how "0 of 60, does
  not reproduce" sits in a ledger beside a real, frequent failure. At the DEFAULT worker count
  (Playwright uses half the cores) the attempts run CONCURRENTLY — the log says so: "Running 3 tests
  using 3 workers" — so there is no cold-then-warm ordering, the repeat NUMBERS are worker labels
  rather than an order, and each copy's own compilation broadcasts to its siblings, which makes the
  sweep OVER-report. Measured on one tree, same commit, same day: 10 of 10 single-attempt cold
  invocations green while `--repeat-each=3` at default workers failed 2 of 12 attempts. Both numbers
  are true and they answer different questions, so never carry an inherited "N of N verified" claim
  forward without asking which shape produced it. A tidy reading of WHICH repeat failed is the trap
  here: two failures landing outside the four `repeat0` slots by chance alone has probability 42%.
- Read the page CONSOLE from the retained trace before theorising; `[Fast Refresh] rebuilding` next to
  a component's own mount log is the whole diagnosis. Copy failure traces OUT of `outputDir` first,
  because Playwright clears it at the start of every run.
- Fixing it by serving a PRODUCTION build is usually WRONG even though it removes HMR entirely:
  `<StrictMode>`'s double invocation of effects is development-only, so a production build silently
  makes every StrictMode guard vacuous while the suite stays green — a change to what is VERIFIED
  wearing a speedup's clothes. See [[strictmode-latches-a-dispose-on-cleanup-resource]].
- CLOSING the HMR socket per browser context is REFUTED, and it reads like the obvious general cure.
  `context.routeWebSocket("**/_next/webpack-hmr**", (ws) => ws.close())` was measured on Next 16.2.9
  at 5 of 5 cold invocations red with ALL THREE attempts failing in each, against 8 red of 12 for the
  same spec WITHOUT it, and the failure MOVED EARLIER: the page never renders at all and the first
  `waitForSelector` times out at 30 s. The dev client is not indifferent to that socket closing — the
  close breaks its own page-load path — so the change was reverted. If you try the transport again,
  hold the route OPEN and drop frames (never connect AND never close) rather than closing it, and
  measure cold before believing it: the refutation took about three minutes.
- WARMING the route in a throwaway pass works, is FASTER (compilation moves out of the timed window),
  and REDUCES rather than cures. Measured: 10 of 10 single-attempt cold invocations green against 4
  of 4 red before, and a full cold suite then passed with it in; but `--repeat-each=3` still failed 2
  of 12 attempts, so the per-attempt rate went from 44% to 17%. It also cures ONE spec and leaves
  every other exposed to its own first-touch compile. Warm the path the spec actually exercises, not
  just the page: opening the lesson was not enough, because the chunks the RECORD press pulls in were
  compiled during the timed take. The general version is to pre-compile every route with the list
  DERIVED from the app directory and asserted complete, since a hand-typed list re-opens the class
  for whatever it misses.
- A prior written finding that "Fast Refresh does not reset that state" need not be wrong: an EDIT is
  hot-swapped with state preserved, while a ROUTE compile pushes an update the client cannot apply
  locally and remounts. Two events, one name — say so, or the next reader re-rejects the finding on
  the strength of the old note. See [[a-codebase-may-have-rejected-your-fix-in-writing]].
