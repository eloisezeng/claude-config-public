---
name: a-sessions-listed-name-may-be-its-truncated-objective
description: A freshly dispatched session can appear in ListAgents under its TRUNCATED OBJECTIVE rather than its name, so SendMessage refuses both the printed row and its [ref] — read the real name from the child's own state.json `name` field, which handoff.sh writes, and address that
scope: global
metadata:
  type: reference
---

A session dispatched by `handoff.sh` is given a short name, but `ListAgents` can list it under the first ~150 characters of its OBJECTIVE instead, ending in its `[ref]`.
Measured 2026-11-29: a child dispatched twelve seconds earlier was listed as `Read the handoff file at /Users/…/handoff-….md. It is your only context: … Objective: Stage 5 of the [89a1e1]`.
`SendMessage` refused that whole string AND the bare `89a1e1` — "No agent named … is reachable" — because the printed row was not the address.

The real name is in the child's own job record: `~/.claude/jobs/<8-hex>/state.json`, key `name` (here `your-extension-project-stage5-handoff-resume`, with `nameSource` beside it).
Addressing that succeeded on the first try.
So when a send to a just-dispatched seat is refused, do not conclude the seat is unreachable or re-dispatch it: read the `name` out of its `state.json` and send again.
This matters most for the override that a successor MUST receive, because its injected system prompt mandates merging on green — see `[[successor-inherits-a-contradicting-system-prompt]]`.
