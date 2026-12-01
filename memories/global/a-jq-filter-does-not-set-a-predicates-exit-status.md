---
name: a-jq-filter-does-not-set-a-predicates-exit-status
description: `gh api --jq '.status=="completed"'` prints false and exits 0, so any wait armed on it settles on its first evaluation
scope: global
metadata:
  type: reference
---

A jq filter does **not** set exit status unless jq is given `-e`. So
`gh api <run> --jq '.status=="completed"'` prints `false` and **exits 0**, and a wait loop armed on
it as a predicate settles immediately and reports the thing finished while it is still running.

Measured 2026-11-23: a deadline-bounded wait on an in-flight deploy exited 0 within one evaluation;
`flyctl deploy` was still running and had three and a half minutes left. Nothing in the output looks
wrong — the waiter's own exit code is 0 either way, which is precisely what "settled" looks like.

**How to apply.** Never use a value-printing command as a predicate. Read the field and branch on it
in the shell (`st=$(... | grep -m1 -E '^status: ' | awk '{print $2}'); case "$st" in completed) exit 0;; *) exit 1;; esac`),
treating an UNREADABLE field as not-settled so the predicate fails closed. Then CONTROL it both ways
before arming — a known in-flight subject must print in-play and a known finished one must print
settled. A predicate that cannot return non-zero is not a cheap check but an absent one, and the
sibling predicate in the same session, controlled from the start, is what makes the omission obvious
in hindsight — `[[control-a-settle-detector-on-captured-output]]` · `[[a-guard-must-be-satisfiable-not-just-failable]]`.

Wrapper caution: a `gh` wrapper may print its own summary and ignore `--jq` entirely, which is a
second, independent way for the filter never to be evaluated.
