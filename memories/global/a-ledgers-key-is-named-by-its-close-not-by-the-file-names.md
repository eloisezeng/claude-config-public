---
name: a-ledgers-key-is-named-by-its-close-not-by-the-file-names
description: An append-only store accepts a write under the wrong key silently; only the gate that reads it at close time names the key, so run the close first to learn it.
metadata:
  type: feedback
scope: global
---

An append-only outcome store does not validate the key you write under, because an unknown key is
indistinguishable from a key whose subject has not arrived yet. So a write under the WRONG key
succeeds, prints `recorded`, and reads as done. The only program that knows the real key is the one
that READS the store at close time, and it names the key in its refusal.

**Why:** measured 2026-11-30 on `~/dotfiles/claude/skills/codex-converge/loop.py`. An inherited
handoff said to record 18 review outcomes under ids carrying a `-r1` suffix, "which is the JOB name
and not the track name", with the warning that the bare spelling "writes rows that close nothing".
That was exactly inverted. All 18 `loop.py finding record` calls succeeded and printed `recorded`;
`finding report` then showed `total 18` with 9 high, 5 medium and 4 low, which is a complete-looking
scorecard. `close-round` refused all three tracks with `6 of 6 finding(s) carry no outcome —
spec-correct#0 … #5` and named the expected spelling. The `-r1` lived only in the verdict FILE
names (`spec-correct-r1.verdict.json`); `jobs.jsonl` records the job `name` as the bare
`spec-correct`, which I had already measured and not read as the answer. Cost: one full
re-recording pass of 18 rows, and 18 permanent stray rows the tool reports as naming no finding.

**How to apply:** before recording a batch into any keyed store, run the CLOSE or the GATE once and
read which keys it says are missing — a refusal that enumerates the expected keys is cheaper than a
batch written twice, and it is available before the first write. Where the store already holds rows,
derive the key from the store's own index (`jobs.jsonl`'s `name` field here), never from the
artifact FILE names beside it, which carry a round or run suffix the ledger does not. An inherited
sentence about a key's spelling is a CLAIM: the writer accepting your row is not evidence it agrees
with you. Strays are usually harmless and should be left rather than rewritten, because a hand-edit
of an append-only store is worse than a row the tool already reports as unmatched.

Related: [[a-declared-gate-command-may-never-have-been-run]] ·
[[a-coverage-ledger-keyed-on-a-free-text-id-reads-full-while-covering-nothing]] ·
[[verify-claims-against-artifacts]]
