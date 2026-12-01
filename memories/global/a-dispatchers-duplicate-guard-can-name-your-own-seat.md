---
name: a-dispatchers-duplicate-guard-can-name-your-own-seat
description: handoff.sh's "a live successor is already on record" fires on the DISPATCHING seat's own record, so it reads as "someone else owns this" when the owner is you — confirm the id against your own job dir before --force, and put --force AFTER the positionals or it is rejected as an unknown option
scope: global
metadata:
  type: reference
---

`handoff.sh <file> <objective>` refuses a second dispatch against a handoff file that already has a live successor on record.
**That record names whichever seat last dispatched against the file — which, when you are handing your own work onward, is YOU.**
The message ("a live successor (`<id>`, working) is already on record — use `--force` to dispatch anyway") reads exactly like a warning that a sibling owns the work, and acting on that reading means standing down from a handoff you are supposed to make.

**Settle it before using `--force`, by identity and not by inference.** The id in the message is an 8-hex job id, so `ls -d ~/.claude/jobs/<id>` plus a look for artifacts you yourself wrote under `~/.claude/jobs/<id>/tmp/` is decisive in one call.
If it is your own seat, `--force` is the correct flag and not an override of anybody's work.
If it is NOT your seat, the guard is doing its job and the standing rules about contested seats apply (`[[a-handoff-doc-must-not-assert-a-drop-it-has-not-made]]`).

**`--force` is parsed only after the positionals.** Written first, it hits the top-level mode dispatcher and comes back as `handoff: unknown option: --force`, which reads as "the flag the error message just told me to use does not exist".
It does exist. Positionals first, flags after — the general form of `[[an-optional-value-flag-eats-the-next-positional]]`.

**A verified dispatch retires the dispatching seat, so your own process exiting right after the launch is evidence the dispatch LANDED**, never that it failed (`[[a-launchers-error-message-may-postdate-its-irreversible-half]]`).
Confirm from the record's tail, which is the only thing that answers: `state=verified`, `session_id=<new>`, `session_uuid=<new>`, an armed `watch_pid_<gen>=<pid>`, and `retired_predecessor=<you>`.

**Measured 2026-11-03, your-web-app draining-deploys lane.**
The guard named `736f9691` — the seat reading the message.
Two calls were spent on the wrong diagnosis (`--force` rejected as unknown because it was written before the positionals), then the dispatch verified as `a54d59a8` and retired `736f9691`, which restarted the process mid-report.
