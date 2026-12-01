---
name: a-guard-can-print-its-problems-and-exit-zero
description: A project guard enumerated nine real problems and still exited 0, so any gate built on its status verifies nothing
metadata:
  type: feedback
  scope: global
---

A guard's printed verdict and its exit status are two separate claims, and the exit status is the one a gate reads.
Measured 2026-12-01 in `your-org/your-extension-project`: `scripts/check-trace.py` printed `9 problem(s):` and named every one of nine
requirement markers that resolved against the wrong document, and `ec=$?` captured immediately — not read off a pipe —
was **0**. The nine were real defects, found and reported, and a workflow gating on that command would have passed the
tree.

**Why:** a guard author writes the reporting half first, because that is the half a human reads, and a missing `sys.exit(1)`
leaves no symptom at all while anybody runs it by hand. The defect only surfaces when the guard becomes a GATE, which is
exactly when nobody is watching its output any more. This is the same fail-open shape as reading a status off a
`;`-joined line, but inside the tool rather than at the call site, so no call-site discipline can repair it.

**How to apply:** before you trust any guard — your own or an inherited one — arm ONE deliberate violation on a COPY and
read its status, not its text. Where a status and a printed verdict disagree, fix the status and pin BOTH directions (a
bad tree exits non-zero, a clean tree exits zero), because a guard has to be shown satisfiable and not only failable. Do
this for every sibling guard in the same run, since they usually share a reporting helper, and report the COUNT that
were fail-open rather than the ones you fixed. Until the status is fixed, any gate that runs it must read its OUTPUT and
say in a comment why. See [[a-guard-must-be-satisfiable-not-just-failable]],
[[control-a-settle-detector-on-captured-output]] and [[verify-claims-against-artifacts]].
