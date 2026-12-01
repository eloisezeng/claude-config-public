---
name: a-merge-wrapper-may-print-merged-for-an-enqueue
description: gh-axi pr merge --auto prints "merged: status: ok" when it has only joined the merge queue, and gh-axi ignores --json and prints lower case, which breaks every grep written against gh's output
metadata:
  type: reference
  scope: global
---

`gh-axi pr merge <n> --auto` prints `merged:` / `status: ok` when all it did was ENQUEUE. Measured
2026-11-14 on PR #603: immediately after that line, `merged_at` was `null`, `auto_merge` was
`null`, and `merge_commit_sha` held only a throwaway test-merge commit. The truth is in GraphQL —
`pullRequest { isInMergeQueue }` and `mergeQueue(branch:"main") { entries { position state } }`,
which read `true` and `position: 1, state: QUEUED`. Reading the wrapper's line as a merge sends you
hunting a deploy that does not exist yet.

Two more facts about the same wrapper, both measured the same day:

- **It ignores `--json`** and always prints its own YAML-ish block, so any field selection is
  silently dropped.
- **Its output is lower case** (`state: merged`, `merged: "<iso8601>"`), so a predicate copied from
  `gh`'s conventions — `gh pr view N --json state | grep -q MERGED` — exits 1 on a genuinely merged
  pull request. A done-check written that way can never pass. Repair the predicate
  (`grep -qi "^  state: merged$"`, proved in both directions) rather than bypassing the gate.

**How to apply:** after any `gh-axi` write, confirm the EFFECT from the API or GraphQL rather than
from the wrapper's own summary line, and never let a wrapper's phrasing stand in for a state
transition. Related: [[a-gate-may-not-read-its-verdict-from-the-gated-party]] ·
[[a-guard-must-be-satisfiable-not-just-failable]] · [[verify-claims-against-artifacts]]
