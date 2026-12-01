---
name: a-gated-deploy-step-makes-the-image-check-unsatisfiable
description: a deploy pipeline that gates its STEPS yields a green, correctly-pinned run that shipped nothing — so "confirm the running image carries your merge SHA" can be unsatisfiable BY DESIGN; read the STEP conclusions and production's image tag, never elapsed time, which a concurrency queue inflates, and report the non-event rather than forcing a deploy
metadata:
  type: feedback
scope: global
---

A deploy workflow commonly decides, inside the deploy job, whether this push can change anything,
and then puts that decision on **every** deploy step as `if: steps.scope.outputs.skip != 'true'`.
The job must be gated that way rather than skipped outright, because a job a filter skips publishes
no status at all and a required check that never reports leaves the pull request unmergeable for
ever.
The consequence is a run that is green, pinned to exactly your merge SHA, with every job `success`,
and which **deployed nothing**.

So a handoff instruction of the form "watch the deploy pinned by your merge SHA and confirm the
running image is `<app>:gh-<your merge sha>`" is not always a check you can pass.
For a documentation-only merge it is unsatisfiable the moment you merge, and no amount of watching,
re-running or re-reading will change that.
A successor that treats it as a required outcome will either force a deploy nobody asked for, re-run
a workflow to chase it, or write a verification sentence it did not earn.

**Nothing in `status`, `conclusion` or the job list says "deployed nothing"** — all three read
exactly as a real deploy does.
A short elapsed time is a hint, and it is NOT a reliable tell: a **concurrency group** (`concurrency:
deploy-group`) can hold the run behind a sibling deploy for minutes, so a non-event's wall clock
reads like a real deploy's. Measured 2026-11-24 on `your-org/your-other-project`: a docs-only merge's
deploy run took about four minutes end to end and shipped nothing, because it spent the first four
of them queued behind a sibling.

**Read the step conclusions and the scope step's own output instead**, which answer directly:

    gh api repos/<O>/<R>/actions/jobs/<id> --jq '[.steps[]|{n:.name,c:.conclusion}]'

A non-event shows the scope step and any freeze re-check `success` and then every real deploy step
(`setup-flyctl`, `flyctl deploy`, the smoke check) **`skipped`** — and `skipped` means NEVER
EVALUATED, so quote the scope step's line (`docs-only change (N path(s)) — skipping …`) rather than
inferring it.

**Then prove it from production, by the identity that would have moved.** Read the running image
tag: on a non-event it names a DIFFERENT commit than yours, usually the last sibling that really
deployed (measured: `Image …:gh-fe3b30b296ed…` at machine version 705, against a merge sha of
`932cab59bb31…`). That is a positive reading rather than an absence, so it cannot be satisfied by
a check that simply failed to look — [[absence-needs-a-probe-that-could-see-presence]].

**Why:** measured 2026-10-28 landing PR #521 (documentation only, one prose file) on
your-other-project. Merge `b1dd4a6f`, deploy run `40738967525`: `deploy interlock` success,
`fly deploy` success, whole run **25 seconds** (17:46:59→17:47:24) and the deploy job itself **10
seconds**, against roughly four minutes for the code merge thirteen minutes earlier. The step
"Decide whether this push can change the running machine" ran `scripts/ci-docs-only.mjs` and printed
`docs-only change (1 path(s)) — skipping install, typecheck, build and the unit suite.` The freeze
precheck still ran and still logged CLEAR; `setup-flyctl`, `flyctl deploy`, the smoke check and both
alarm steps were all skipped. The box's image was byte-identical before and after the merge —
`your-app:gh-5dcb8f3f…`, machine `28692e4c929ed8`, version 576, `LAST UPDATED`
`17:36:45Z` on both reads — which is the positive proof that nothing was replaced rather than an
absence of evidence.

**How to apply:**
- Read the **step** conclusions, not the job's. Pull the run log and find the scope/decide step's own
  output; it names the decision and usually the paths it saw. A job's `success` is compatible with
  every interesting step having been skipped.
- When the artifact is absent by design, say so and verify **what does exist**: that the change is on
  the default branch, and that production is **unchanged**. Prove the second from an identity that
  would have moved — the image tag plus the machine's `LAST UPDATED`, read before and after — so
  "nothing happened" is a measurement and not a shrug.
- Do **not** force the deploy, re-run the workflow, or push an empty commit to trigger one. A
  docs-only change not restarting production is the pipeline working, and restarting the single
  machine to satisfy a sentence in a handoff is a real cost paid for a cosmetic one.
- Write the instruction better next time: pin the requirement to the **stage that owns** the
  artifact, and make the docs-only branch explicit ("confirm the image, OR confirm the scope step
  skipped the deploy and the box is unchanged"), so the successor has a reachable pass on both paths.
- A green deploy that deployed nothing also means the freeze gate was still consumed and still read
  CLEAR, so a CLEAR freeze is not evidence that a deploy occurred either.

Related: [[watch-the-run-you-triggered]] · [[a-deploys-artifact-is-not-a-lazily-triggered-effect]] ·
[[verify-claims-against-artifacts]] · [[a-guard-must-be-satisfiable-not-just-failable]] ·
