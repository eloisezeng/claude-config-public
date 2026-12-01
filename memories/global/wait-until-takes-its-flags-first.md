---
name: wait-until-takes-its-flags-first
description: wait-until takes FLAGS FIRST with `--` before the predicate; written predicate-first its flags are appended to the predicate's own argv, so the deadline is never set and the predicate fails on every evaluation
metadata:
  type: feedback
scope: global
---

`~/dotfiles/claude/bin/wait-until` takes its options FIRST and separates the predicate with `--`, which its own usage block shows:

    wait-until --label="CI run 123" --timeout=1800 --interval=20 -- gh-axi run view 123 --json status

Written the other way round — predicate first, flags after — the flags are **not parsed as flags at all**.
They are appended to the predicate's own argv, and two things fail together in a way that is invisible from the outside.

1. **The predicate fails on every evaluation**, for a reason that has nothing to do with the condition. Measured 2026-11-29: `grep -q "<pattern>" <file> --timeout=1200 --interval=20` exits **2** on this machine, because `grep` here is ugrep and it rejects the unknown option; the same command without the trailing flags exits **0**. The wait therefore cannot ever succeed, and an armed wait that returns nothing is indistinguishable from patience. The predicate is run as an **argv array**, never through a shell, so a predicate written as one shell string — a pipeline, a redirect, a `VAR=$(...)` prefix — is looked up as a filename and exits **127** on every evaluation, writing nothing at all: measured 2026-11-29, `GH_TOKEN=$(gh auth token …) ~/.claude/bin/ci-green.sh <sha> origin/main > <log>` gave 181 evaluations at exit 127 across a full hour with the log file never created, while the answer had been GREEN for most of it. A predicate needing shell syntax goes after `--` as `bash -c '<string>'`.
2. **The deadline is never set.** `--timeout` is swallowed with the rest, so the wait sits on `wait-until`'s default 4-hour cap rather than the bound you wrote. Measured: a wait meant to give up after 20 minutes was still running at 58 minutes, on a file whose answer had been readable for 57 of them, and would have held until the 4-hour cap.

A standing directive in `CLAUDE.md` says "`wait-until` (predicate first)", and that parenthesis is **wrong**: the tool's usage block and its behaviour both say flags first. Trust the tool's own `--help`, which is an artifact, over the directive's summary, which is a claim.

Two further consequences worth keeping:

- **`ec=$?` after a pipeline reads the LAST component's status**, so `wait-until … | tail -3` followed by `ec=$?` reports `tail`'s 0 and never the wait's own exit. Capture the wait's status on its own line — `[[a-control-must-match-the-probes-shape]]`.
- **Read the artifact before believing the wait.** The condition's own file said `GATE_FAILED_STEPS=0` the whole time. A wait on a file is cheap to short-circuit: read the file once before arming the wait, and again the moment it returns, rather than letting the wait's silence stand for the answer — `[[a-briefs-cause-plus-wait-is-a-hypothesis-you-can-sit-inside]]` · `[[delegate-waits-must-be-harness-tracked]]`.
