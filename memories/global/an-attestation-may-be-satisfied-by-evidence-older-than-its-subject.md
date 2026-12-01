---
name: an-attestation-may-be-satisfied-by-evidence-older-than-its-subject
description: A generator that certifies "reviewed by an independent party" may accept an artifact that predates the commits it certifies, so it returns CONVERGED for work nobody read — check the ORDERING between the evidence and its subject, never just its existence.
metadata:
  type: feedback
scope: global
---

A mechanism that certifies a property of some work — "reviewed by a non-author", "approved",
"signed off", "tested" — usually decides by asking whether an EVIDENCE ARTIFACT EXISTS in the right
place with the right label. Existence is not the property. The artifact can be older than the work
it is now being read as covering, and then the certificate is false while every check reads green.

Measured 2026-11-12 on `codex-converge`'s `loop.py converge`: after two new commits were pushed, it
returned `EXIT=0, "CONVERGED … 1 range(s) each reviewed by a non-author"` over the widened range
with **no review of those two commits having happened**. Its complement rule is satisfied by ANY
`party=codex` review artifact in the arc, and it never compares that artifact's time to the commits
it claims to cover. The file it wrote claimed all 24 commits, two of which — including a production
diff — no reviewer had ever read. The CI gate downstream (`ci-convergence-line.mjs`) cannot catch
this either, and says so in its own docblock: it recomputes the COMMIT LIST from git but cannot
verify that the reviews happened, which is
`[[a-gate-may-not-read-its-verdict-from-the-gated-party]]`.

**How to apply:** before committing or reporting any such certificate, name the evidence artifact
and compare its timestamp to the subject's. If the evidence predates the subject, the certificate is
a claim to EARN rather than to generate — buy the review, then regenerate. Expect the tool to pass
either way, so the ordering check is yours and not the tool's. The same shape covers a cached test
result read as covering a new commit, a stale approval on a force-pushed branch, and a sign-off
whose artifact names no sha at all — `[[verification-claims-are-earned-per-item]]`,
`[[verify-claims-against-artifacts]]`.

The buy was worth it rather than ceremonial, which is the other half of the lesson: that one review
re-derived nine guard values independently and found a real medium finding the authoring side had
not seen.
