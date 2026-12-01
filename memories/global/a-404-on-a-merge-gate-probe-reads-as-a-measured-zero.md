---
name: a-404-on-a-merge-gate-probe-reads-as-a-measured-zero
description: A 404 from a permission boundary is indistinguishable from a true zero on every merge gate that counts things — control the probe against a subject that WOULD answer, then enumerate the machine's other accounts
metadata:
  type: feedback
scope: global
---

A `404` is the answer a permission boundary gives when it will not even admit the subject exists, so on any gate whose question is "how many?" it is byte-identical to a measured **zero**.
That makes it the most dangerous refusal there is for a merge gate, because every such gate passes on zero: no required checks, no workflow runs, no branch protection, no open pull requests, no deploy in flight.
A 403 announces itself as a refusal. A 404 announces itself as an absence, and the gates you most want to be empty are exactly the ones it will happily report as empty.

**Control it with the SAME probe against a subject that would answer, not with a different probe.**
Testing the pieces in isolation is a second measurement that happens to be green, never a control — the control has to reproduce the failing probe's shape.
One call of the same form against a public repository with CI returned `470` check runs while every call for the target repository 404'd, including the plain repository-metadata call.
That last detail is the tell worth looking for: when a probe for the subject's *name* 404s too, nothing you read about it is a measurement of it.

**Then enumerate the machine's accounts before concluding anything.**
`gh auth status` lists them, and exactly one is active; the inactive one routinely holds the access, because the active account is the personal one and the repository belongs to an organisation.
Re-run every number under that token — `GH_TOKEN=$(gh auth token --user <other>)` — and say which token produced them.
Git-level access is a separate credential and proves nothing about the API account: `git fetch` and `git ls-remote` both worked throughout, which is itself a reason the 404s read as plausible.

Measured 2026-11-28, merging into `your-org/your-extension-project`: the personal account 404'd on `repos/.../actions/workflows`, `actions/runs`, `commits/<sha>/check-runs` and `branches/main/protection`, which would have been recorded as "no CI exists, nothing in flight, nothing protected — every gate passes".
Under the organisation account's admin token the real answers were `total_count: 0` workflows, `0` runs, `0` check runs and "Branch not protected", so the conclusion survived — but that is the outcome, not the reasoning, and it had one chance in four of going the other way.

Related: [[a-403-from-a-protected-edge-may-name-your-client]] · [[absence-needs-a-probe-that-could-see-presence]] · [[a-control-must-match-the-probes-shape]] · [[standing-grant-to-push-and-dispose-lanes]] · [[a-declared-branch-rule-may-enforce-nothing]]
