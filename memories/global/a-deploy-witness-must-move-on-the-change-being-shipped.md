---
name: a-deploy-witness-must-move-on-the-change-being-shipped
description: a repository's standing deploy proof is derived from ONE surface, so a change outside that surface makes the proof unsatisfiable by construction and a green tick becomes the only evidence left — decide BEFORE merging which observable this particular change moves, and where none exists, download the deployed artifact from the provider and grep for an identifier the pre-merge tree does not contain, with an absent-needle control beside it
metadata:
  type: feedback
scope: global
---

A repository that has solved "did the deploy really land?" once tends to have exactly one answer, and that answer is derived from one surface.
Here it was a `?v=` cache-busting token hashed from the front-end code assets: any change to `public/` moves the token, and the live page's token is the proof.

The trap is that the proof's inputs and the change's surface are two different sets, and nobody notices until they are disjoint.
A change confined to `worker/`, `migrations/` and `agents/` touches no asset the token hashes, so the token CANNOT move — not because the deploy failed, but because arithmetic says so.
The sibling candidate was no better: the health endpoint reported `database` / `sending` / `rateLimit` capability flags, and the change altered how the rate limiter derives its key, not whether it has one.

Say that out loud BEFORE the merge, in the artifact, rather than discovering it afterwards while hunting for a witness.
Otherwise the only evidence left is the provider's green tick, which is what every rule here already says is not a deployment.

**What to use instead, in descending order of strength.**

1. **The deployed bytes.** Most providers will hand back the script they are running. Cloudflare answers `GET /accounts/<id>/workers/scripts/<name>` with the live bundle; the wrangler OAuth credential on macOS is at `~/Library/Preferences/.wrangler/config/default.toml`, not `~/.wrangler`. Grep it for an identifier the change introduces. Check `minify` first — an unminified bundle preserves function and const names, so a local helper is a usable needle; a minified one leaves only string literals, and a change that adds no literal leaves nothing.
2. **A version identity that moves.** Record the live version id BEFORE the merge, read it again after, and report both with their creation timestamps against the merge time. This proves a deploy ran; it does not prove which code it carries, so it is the fallback, not the answer.

**Two controls, because a grep over 752 KB of bundle will match something.**
Control A is the one that matters and is easy to skip: verify the needle appears in ZERO files of the PRE-MERGE tree, so its presence in the live bundle can only have come from this merge.
Control B is the absent needle — grep the same file for a string that cannot be there and require 0.

Measured 2026-11-29 on `your-university_scheduler` PR #148: the live bundle came back HTTP 200 at 752,173 bytes carrying `maskToPrefix` 4, `SIGN_IN_NETWORK_IPV` 4, `formatIPv` 4, `parseIPv` 8; all four were absent from `worker/` at the pre-merge main and present in `worker/signin.js` at the merge sha, and two invented needles counted 0.
The live worker version moved `4d75262e…` (22:18:14Z) to `dc48fa8d…` (22:25:54Z), 43 seconds after the merge.

Related: [[watch-the-run-you-triggered]], [[a-gated-deploy-step-makes-the-image-check-unsatisfiable]], [[a-queued-check-suite-with-no-runs-is-a-deploy-that-never-started]], [[absence-needs-a-probe-that-could-see-presence]].
