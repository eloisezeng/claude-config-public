---
name: a-retiring-seat-leaves-its-wait-loops-armed
description: Retiring a seat kills one pid and leaves every shell wait loop it armed polling for ever; arm waits through bin/wait-until, and judge a found loop by its ARMER for a poll loop and by its SUBJECT for a dispatcher
metadata:
  type: feedback
---

Retiring a seat kills exactly ONE process — the `claude` process, bound five ways, `SIGKILL` after a 10 s grace — with no process-group kill and no descendant sweep.
Every shell wait loop that seat armed survives it, polling for ever, writing into a pipe whose reader is already gone.
Measured 2026-11-14, after the user asked "why's one shell running?": four loops alive, one legitimate and three orphaned at 11, 15 and 17 days, each waiting on an artifact its own dead session was the only possible writer of.
The 17-day one polled the GitHub API every 20 s, which is roughly 75,000 calls for a run that had completed long before.
The same finding had been filed once on 2026-11-03 and closed per-instance.

**Why:** a wait loop has no deadline, so "the condition has not come true yet" and "the condition can never come true" are the same state for ever, and nothing on the machine sweeps — no crontab, and a `SessionEnd` hook cannot help because a SIGKILLed process runs no hook.

**How to apply:** arm every wait through `~/dotfiles/claude/bin/wait-until` (predicate evaluated before the first sleep, hard-capped at 4 h, prints its evaluation count on expiry), never a bare `until …; do sleep N; done`.
`hooks/orphan-watcher-audit.mjs` runs at each session start and reports what it finds.

**Two words that are not the same session.** The ARMER is the session that started the loop, and its uuid is in the loop's own argv.
The SUBJECT is what the loop waits on.
A poll loop's only product is a line of output delivered to its armer, so a dead armer makes it useless whatever its subject does — but a DISPATCHER (`handoff.sh --watch`) is the opposite shape, because its subject is a third-party seat.
The same sweep found a live dispatcher whose armer had been retired and whose subject session was working; keying on the armer alone would have killed it mid-flight.
Judge a poll loop by its armer, a dispatcher by its subject, and never by `ppid=1`.

**A terminal record can be STALE, so it is never the only evidence.** Measured 2026-11-16 on this machine: SEVEN sessions read `done` or `failed` while a live `claude --resume` process was running for them, one for over two days — resuming a retired seat does not rewrite its record.
A resumed process carries its own transcript path, and therefore its uuid, in its argv, so presence is directly measurable and positive presence OVERRIDES the record.
Exclude wait loops from vouching: two orphans armed by one dead session both carry its uuid, and letting them answer for it is a gate reading its verdict from the gated party.

**A kill needs a positive terminal record, never an inference.** Measured over 295 job records in both configuration roots: 289 `done`, 5 `blocked`, 1 `failed`.
A session AWAITING INPUT reads `blocked`, so `blocked` is alive; an interactive session has no record at all and its loops can therefore only be reported.
The audit kills only a loop that is over 6 h old, calls a network service, carries no token suggesting its body acts when the wait ends, and whose single argv uuid resolves to `done` or `failed`.
Age is the real safety margin: every CI run and deploy here finishes inside an hour, and `wait-until`'s own 4 h cap sits below the 6 h floor, so a helper-armed wait can never reach it and the kill set is exactly the loops that bypassed the helper.

Related: [[a-poll-loop-inherits-its-predicate]] · [[a-standdown-must-disarm-the-shell-watchers]] · [[liveness-ages-from-the-last-turn-not-file-mtime]] · [[a-blind-poll-sleep-bills-the-fast-path]]

**Size the deadline to the work, not to the helper's cap.** the user, 2026-11-24, on a watch armed with `--timeout=14400` over a test whose searches took ~4 min each: "4 hours sounds too long, what about 15 minutes" — then asked for shorter watches in the future.
**Why:** the 4 h clamp exists so a FORGOTTEN loop dies before the orphan auditor's 6 h floor; it says nothing about how long the subject takes, and a deadline far beyond the expected finish turns a stuck subject into hours of silence before anyone hears.
**How to apply:** measure (or state) the expected duration first, set `--timeout` to roughly twice it, and pick an interval giving several checks inside that window (15 min → every 60 s). When the deadline passes, REPORT the subject's state and re-arm only after saying so — an expiry is a checkpoint, not a failure.
