---
name: pin-an-unlabelled-deployment-by-a-repeated-offset
description: A deploy log with no commit field is pinned by correlating its timestamps with the checks' across several consecutive heads, and a bundled change's content half may have no observable subject at all
metadata:
  type: feedback
scope: global
---

A vendor deploy log that carries no commit field cannot answer "is this deployment mine?", and "the
latest deployment" is not a measurement — a sibling merging inside your window makes it somebody
else's. Pin it by CORRELATION over several consecutive heads rather than over yours alone: read each
head's commit time, each deployment's creation time, and each head's own deploy check's timestamps,
then look for a repeated OFFSET. One row is a coincidence; the same offset on three consecutive rows
is the identification. Measured 2026-11-28 on Cloudflare Workers Builds: `wrangler deployments list`
printed `Source: Unknown (deployment)` and no message for all three deployments, while each one
preceded its own `Workers Builds` check by about seven seconds across three consecutive `main`
heads, which named the third as the merge's own.

Then ask what the content half can even be ABOUT. A change internal to a compiled or bundled
artifact may have NO observable subject: the bundle is not served (a publish-surface guard usually
asserts exactly that), no route echoes it, the vendor's CLI exposes neither content nor size, and the
path may be gated on a credential that does not exist, so no request can reach it with or without
one. That is a fact about the change, not a check you skipped, and it is reported as such — name each
avenue you closed. What remains confirmable is the build pinned by your SHA succeeding, the
deployment it produced identified by the correlation above, and the live response's stable half being
byte-equal to THAT COMMIT's own producer, which the repository's own live-versus-producer check will
usually run for you.

Related: [[watch-the-run-you-triggered]] · [[a-gated-deploy-step-makes-the-image-check-unsatisfiable]] ·
[[a-deploys-artifact-is-not-a-lazily-triggered-effect]] · [[merging-is-restarting-production]] ·
[[the-product-may-already-own-the-write-path]]
