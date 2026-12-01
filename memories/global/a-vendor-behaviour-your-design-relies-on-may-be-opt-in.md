---
name: a-vendor-behaviour-your-design-relies-on-may-be-opt-in
description: a third party performs the helpful behaviour only when the request ASKS for it, so implementing the receiving half leaves an unreachable branch that no test, typecheck or review round can see
metadata:
  type: feedback
scope: global
---

A platform behaviour your design depends on is often **opt-in through a field on the request**, and
implementing the RECEIVING half of it compiles, reviews and tests as complete. Read the vendor's
documentation for the FIELD that requests the behaviour, not only for the behaviour, and for every
such dependency classify it: *requested explicitly in the code*, *a documented default correctly
relied on*, or *assumed* — the third is the defect, and it is invisible to every local judge, because
no test and no typecheck can reach a fact about a third party's defaults.

**Why:** a converged spec asserted, as a flat fact, "on a failed replay the issuing machine gets the
request back carrying `fly-replay-failed`", and the routing function implemented exactly that branch,
with a comment promising the path. Fly performs it only when the `fly-replay` header carries
`fallback=force_self`, which the code never sent, so the branch was unreachable in production. Three
review rounds, a green CI and 3,187 passing tests rode along with it. Only a LIVE row caught it, and
only after an unrelated fix to the test client's connect ceiling let that row see the real answer
instead of its own timeout: the player waited **44,916 ms** for a dead transport where a `NOT_FOUND`
was specified, and the sibling case had already been priced at a **503 after 38.3 s** by an earlier
measurement nobody connected to the branch.

**How to apply:** when a spec states a vendor behaviour as a fact, go to the vendor's own page and
find the field; a sentence of theirs saying the behaviour happens "when X triggers" is naming a
precondition, not describing a default. Grep the tree for every emission site of that request and
assert the COMPLETE outgoing value byte-for-byte, never three substrings — the defect wears the
costume of a correct value that simply asks for nothing else, and an equality assertion titled for
the field it does check ("names the instance") is what pins it. Render any duration or quantity in
the unit the vendor parses, since a bare number is a different value. Prefer the narrow form of the
opt-in over the permissive one when the narrow one names the party that holds the state the answer
comes from. Fix the vendor-facing value in ONE producer and make every other site IMPORT it, so the
wire tests prove only that the value travels and one file states what it is; a mutant removing the
opt-in must then be killed by that one file and must leave the travel tests green. Correct the spec
sentence in the same commit, and sweep the remaining vendor calls as their own round rather than
closing on the instance — `[[a-vendor-queue-may-reject-the-type-not-the-contents]]` ·
`[[verify-claims-against-artifacts]]` · `[[absence-needs-a-probe-that-could-see-presence]]`
