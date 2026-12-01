---
name: handoff-sh-options-follow-the-objective
description: handoff.sh parses its flags AFTER the objective, so a flag placed before the handoff path dies as "unknown option" — which reads exactly like the flag not existing
metadata:
  type: reference
scope: global
---

`~/dotfiles/claude/hooks/handoff.sh` parses its flags from what REMAINS after the handoff path and
the objective have been shifted off, so the grammar is:

```
handoff.sh <absolute-handoff-path> -- "<single-line objective>" [--force] [--dry-run] [--no-watch] [--no-retire] [--model M] [--cwd D] [--permission-mode P]
```

A flag written BEFORE the path exits with `handoff: unknown option: --force`, which reads exactly
like the flag not existing — and that sentence is the one already recorded as misleading in
[[a-launchers-error-message-may-postdate-its-irreversible-half]].
Settle it with `--dry-run` in the trailing position before concluding anything: the dry run prints
the `claude --bg` line, the model, the permission mode and the lane it would register, and it
launches nothing.

Two other refusals are grammar, not state: the objective must be a SINGLE LINE (a newline in a
record value can forge another field and defeat the duplicate-dispatch check), and a dispatch onto
a handoff whose record already names a live successor refuses until `--force` — which is the normal
case when the seat dispatching is itself that recorded successor.

Measured 2026-11-09: `--force` before the path printed `unknown option`, the same flag after the
objective dry-ran correctly and then dispatched, and the record confirmed `state=verified` with the
dispatching seat retired.
