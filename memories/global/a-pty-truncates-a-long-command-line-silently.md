---
name: a-pty-truncates-a-long-command-line-silently
description: A pty in canonical mode cuts an input line at its own limit, so a base64-into-ssh transport fails silently for any script over ~1 KB and reads exactly like a slow query
metadata:
  type: reference
scope: global
---

`ssh`/`fly ssh console -C "sh"` allocates a **pty**, and a pty in canonical mode TRUNCATES an input
line at its own limit (commonly 1024–4096 bytes).
So the common `printf 'echo <base64> | base64 -d > /tmp/x.mjs && node /tmp/x.mjs' | ssh host sh`
transport fails for any script over about a kilobyte, and it fails in the worst available way: the
remote shell sits on an unterminated command, the stream never closes, and the run is
**indistinguishable from a slow query**. Measured 2026-11-25: a 5,710-byte single-line base64 was cut
in half, and I killed the run at ten minutes believing it was an unindexed table scan on a 37 GiB
database.

**Chunking into short `printf >> file` lines does not fix it.** A pty has no flow control, so lines
are dropped under pressure; the decode then succeeds partially and the interpreter dies with a
truncation error such as `SyntaxError: Unexpected end of input`.

**The working transport is sftp, which never touches the terminal:**

```
echo "put /abs/local/probe.mjs /remote/.p<epoch>.ext" | <sftp-shell-for-this-host>
printf 'node /remote/.p<epoch>.ext\nrm -f /remote/.p<epoch>.ext\nexit\n' | ssh host sh
```

Check the `<n> bytes written` receipt against the local `wc -c` — that is the transfer's own proof.
Use a unique epoch-stamped remote name, because some `sftp put` implementations refuse an overwrite
and still exit 0. Keep the subsequent command line short so the limit is never in play.

Two habits that turn this class from a lost afternoon into a line of output: give any remote probe a
cumulative **time-budget guard** that converts its remaining statements into `skipped` rather than
letting the run degenerate (mine fired at 316 s and meant nothing had to be killed), and print a
`===BEGIN===`/`===END===` pair so a truncated channel is visible rather than inferred.
Related: [[a-tail-window-is-not-a-failure-report]] · [[verify-claims-against-artifacts]]
