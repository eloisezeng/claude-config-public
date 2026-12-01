---
name: an-and-chain-makes-a-probes-absence-report-conditional
description: "An existence check chained behind an unrelated predicate with `&&` never runs when that predicate exits 1, and the chain's `|| echo \"not found\"` then names the LAST subject — so the absence report is a measurement of the chain's exit status, not of the filesystem"
metadata:
  node_type: memory
  type: reference
  scope: global
---

A `&&` chain makes every later element's report conditional on every earlier element's exit status.
So a probe written as `grep -n X file | grep -v test && ls -la <path> || echo "NO FILE"` prints `NO FILE` whenever the grep finds nothing — the `ls` never runs at all, and the message names the path rather than the grep.
The output is a measurement of the chain, and it is phrased as a measurement of the subject.

**Measured 2026-11-25.**
A successor seat reported an operational lane file at `~/.claude/ops/lanes/outreach-lead-keep-reason.md` as absent and began writing it fresh.
Its probe ran the existence check as the tail of an `&&` chain whose previous element was `grep -n "dp_leads" … | grep -v test`.
That grep matched nothing and exited 1, the chain short-circuited, the `|| echo "NO LANE FILE"` branch fired, and the `cat` never executed.
Run on its own, `ls -la` returned the file at 1,941 bytes.
The cost was nearly a destructive one: a fresh write would have dropped four measured facts and the front-matter `lane:` line the ledger's status writer requires, after which a close records the lane done while the file still reads `status: open`.

**Why this one is hard to see.**
The failure branch carries the author's expectation, and the printed string names the subject the author was thinking about, not the command that actually failed.
Nothing in the output mentions the grep.
`set -e` does not help, because the `||` is what the chain is for, and `set -o pipefail` is a different mechanism from this one — see [[a-pipefailed-grep-q-makes-the-passing-branch-unreachable]] for the `grep -q` + `SIGPIPE` + 141 case, whose remedy (drop `-q`, redirect) does not apply here.

**How to apply.**
Give an existence or absence check its own command and read its exit code by itself, never as an element of a chain whose earlier elements answer a different question.
Where several facts are wanted in one call, run each on its own line and label its output, rather than joining them with `&&`.
Never read an exit status off a `;`-joined line either, whose status is its last component's — see [[a-control-must-match-the-probes-shape]].
When any probe reports absence, re-run the single bare command before acting on the answer, and settle authorship of a file that turns out to exist by ORDERING (its mtime against the time your own process started), not by re-reading it, because "it is there now" is equally consistent with someone having just created it — [[re-read-cannot-tell-wrong-from-acted-on]].
This is the shell-plumbing instance of [[absence-needs-a-probe-that-could-see-presence]]: the probe had no reachable branch that could see presence, because the branch that would have looked was unreachable whenever the unrelated grep came up empty.
