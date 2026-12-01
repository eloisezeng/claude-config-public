---
name: a-ratchet-lands-into-a-tree-that-kept-growing
description: A ratchet you lower lands on members that ARRIVED while you worked, authored against the old limit — re-census on the MERGED tree and fix the inbound member in the same change
scope: global
metadata:
  type: feedback
---

A ratchet is a claim about a POPULATION, so lowering one lands on every member that arrived while you were working — and an inbound member was authored against the OLD limit, by someone who had no way to know a lower one was coming.
Your whole arc's evidence was measured on the branch, where that member does not exist, so every gate reads green and the red appears only after the merge, on a line your diff never touched.

**Why:** the gate and the subject move independently.
A shared trunk with other writers on it is a moving population, and a ratchet's census is a measurement with a timestamp: it answers for the tree you ran it on and for no other.
A fast-forward that git calls clean is still a POPULATION change, which is the half `git merge --ff-only` cannot see — it checks that no LINE conflicts, never that no MEMBER broke the rule.
That makes this a sibling of [[merge-clean-is-not-merge-correct]]: the conflict-free merge is the dangerous case precisely because nothing stops to ask.

**How to apply:** before landing any ratchet, re-run the ratchet's OWN census on the MERGED tree rather than the branch, and read the resulting COUNT rather than the colour of your earlier run.
Treat an inbound over-limit member as IN SCOPE and fix it in the same change — a check that fires is fixed, never argued past and never deferred to its author, who has already moved on ([[a-declared-gate-command-may-never-have-been-run]]).
Apply the arc's own method to that member rather than a quick exemption, so the population stays uniform and nothing carries a grandfathered pass.
The ratchet's OWN TESTS are members of that population too, and a test that RESTATES the limit goes stale the moment you lower it — worse, it reddens pointing at your change rather than at itself, and its negative controls (the "in budget" fixture) fail first.
Make the test derive the limit, the fixture sizes and every asserted number from the same baseline file the guard reads, so nothing has to be re-typed at the next ratchet.
Expect the inbound member to land INSIDE your own edits: resolve that conflict as a union BY CONSTRUCTION, asserting the result is exactly one member longer, never with `--ours`/`--theirs`, which discards every non-conflicted line in the file.

**Measured 2026-11-18:** while one change lowered `directive_max_bytes` 977 → 700 B across 69 trimmed CLAUDE.md working directives, another session appended a 70th at 958 B — plus its index line and its body — about ten minutes before the fast-forward.
`main` had moved `2e8462c` → `a96169d`, and the rebase raised exactly one conflict, because the new line sat between two lines the branch had rewritten.
Landing without re-censusing would have shipped a red `--check` on `main` from a line the diff never touched.
Trimmed by the same witness-checked method (958 → 689 B), the merged tree read 189 directives, 0 over the target, 0 B of debt.
