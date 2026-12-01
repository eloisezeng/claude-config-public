---
name: a-waits-broken-liveness-clause-returns-early-and-reads-as-a-death
description: A pgrep usage error inside a wait predicate makes an early return indistinguishable from a finished panel, and a verdict read mid-write reads as a killed lens
metadata:
  type: feedback
scope: global
---

`pgrep -cf "two words"` is a USAGE ERROR, not a count: `pgrep` takes one pattern argument, prints its
usage to stderr and exits 2. Inside a wait predicate written as
`live=$(pgrep -cf "run-codex.sh --policy-version" || true); [ "$n" -eq 3 ] || { [ "${live:-0}" -eq 0 ] && [ "$n" -ge 1 ]; }`
that makes `live` EMPTY, so `${live:-0}` is 0, so the "everything exited and at least one landed"
fallback fires the moment the FIRST member finishes. The wait exits 0 and reports success.

**The compound failure is what costs the time.** The early return lands while the other members are
still working, so their verdict files do not exist yet — and a launcher that renames its verdict into
place at the end leaves NO file at all while it runs, not a partial one. Absent verdict plus a liveness
probe that cannot see anything reads exactly like "they were killed", so I wrote up a process-group
reap, a mechanism, and a remedy for a panel where nothing had died: one lens had already finished
(`rc=0 in 5m14s`, tier verified) and was caught mid-write, and the third was alive the whole time and
simply had a flat log, which is a reasoning block (`[[a-flat-run-log-is-a-reasoning-block-not-a-dead-child]]`).

Three rules, in the order they would each have stopped it:

1. **Run a liveness predicate ONCE by hand and read its exit code before arming it in a wait.** A
   predicate that exits 2 is not a predicate. `[[absence-needs-a-probe-that-could-see-presence]]`.
2. **Age each member from its OWN record, never from a process probe**: the launcher's `[watchdog]
   verdict written` line, its `[watchdog] tier actually used` line, and the ledger's `done rc=… in …`
   row. A member with a start row and no end row is unfinished, which is not the same as dead.
3. **Two log-size samples ~30 s apart decide a flat log**, and compare each against the size you read
   EARLIER in the session — both of mine had grown since the previous read, which alone refuted the
   death. `[[liveness-ages-from-the-last-turn-not-file-mtime]]`.

The incidental notice I promoted to a cause: `run-codex.sh: child setpgid (<pid> to <pid>): Operation
not permitted` prints on every launch in this environment and is harmless — every one of those runs
completed. A notice that appears on the healthy members too explains nothing.

Do not clear a `<out>.runlock` on the strength of such a reading; the lock belongs to a run that may
still be alive, and the launcher takes it precisely to stop a second run aiming at the same verdict path.
