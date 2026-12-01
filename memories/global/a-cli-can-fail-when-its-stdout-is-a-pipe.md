---
name: a-cli-can-fail-when-its-stdout-is-a-pipe
description: A CLI that works redirected to a file can fail outright when piped, so a gate written as `tool | grep -q` tests the pipe and never the subject
metadata:
  type: reference
scope: global
---

A command-line tool may inspect its own stdout and behave differently when it is a PIPE rather than a file or a terminal, so `tool | grep -q X` is not the same check as `tool > f && grep -q X f`.

Measured 2026-11-20 on `fly ssh console -a <app> --machine <id> -C "grep -rl <pattern> /app/.next"`: redirected to a file it exits 0 and writes the four matching paths to stdout, and piped to `cat` it writes 2,038 bytes of `Oops, something went wrong! Could you try that again?` and never runs the remote command at all.
`pipefail` is not involved — the pipe fails with it both on and off — so the usual diagnosis is the wrong one, and the tool's own exit status is the signal to read.

The same declared gate carried a second, independent defect worth pairing with this one, because they hide each other: **`grep -rl` prints FILE NAMES**, so `grep -rl X … | grep -q X` matches the pattern against paths that cannot contain it.
That check was unsatisfiable by construction whatever the deploy did, and it would have read as "the work is not finished".

**How to apply:** capture to a file, then assert on the file, and assert the SHAPE of a success — the expected artifact path is NAMED — never non-emptiness, which an error page satisfies just as well.
Control every such check against a pattern the artifact cannot contain, so a passing side and a failing side are both demonstrated.
See [[a-declared-gate-command-may-never-have-been-run]] for why an inherited gate must be run the turn it is inherited, and [[a-control-must-match-the-probes-shape]].
