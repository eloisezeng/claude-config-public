---
name: a-shell-word-can-name-a-different-program-on-each-system
description: A guard that NAMES a path, a command word or a shell runs a different program on each OS, so resolve the capability by probing it and let the guard fail closed
scope: global
metadata:
  type: feedback
---

A guard's green run on your own machine says nothing about any other machine when the guard
NAMES something whose meaning is per-platform. Three instances cost one merge-gate run each in a
single arc, and all three read as a different bug from the symptom:

- A cache lookup hard-coded `~/Library/Caches/ms-playwright` and reported "no browser in the
  cache" on every linux host, which read as a broken install step rather than a path.
- `xargs -0 command grep` could not be EXECUTED on linux, because `command` is a file on darwin
  (`/usr/bin/command`) and only a shell builtin on linux. `xargs` execs its argument, so the
  middle stage of the pipeline produced nothing, `wc -l` honestly reported 0, and every approved
  exemption was reported stale with a message inviting the next reader to delete them.
- `executable="/bin/sh"` with `set -o pipefail` accepted the option on darwin, where `/bin/sh` is
  bash in POSIX mode, and exited 2 on the linux runner, where it is dash. The option is not POSIX.

**Resolve the CAPABILITY by probing it; never name the path or the word.** A path that works on
one machine proves nothing about the other, and a shell that exists and rejects the option is no
use: probe `set -o pipefail` and keep the first candidate that accepts it, search every cache root
the vendor's own rule allows, and run a word like `command` inside `sh -c` so it means the builtin
on both systems. Raise rather than falling back to the capability's absence.

**Fail closed, and that is what makes each instance one commit instead of a lost tree.** The
second and third instances cost one commit each precisely because the guard refused and quoted the
shell's own message instead of reading a stage that never ran as an empty result. A guard that
reads "I could not look" as "I looked and found nothing" is loud in exactly the wrong direction.

**No outcome row on your own host can catch this class**, because the named thing WORKS there —
that is why the defect survives every local run. The row that can is a structural one: rebind the
resolver to a capability-lacking candidate and require the consumer to refuse, which proves the
consumer READS the resolver rather than a literal of its own. Reading the source for a mention of
the resolver passes on the half-done fix. Where the host happens to ship the rejecting program
(this laptop has `/bin/dash`, which exits 2 on `set -o pipefail`), drive the negative side with
THAT rather than an invented failure, and report the row as unproven rather than skipped on a host
that has none.

Related: [[a-mention-is-not-a-property]] · [[a-guard-measured-on-the-wrong-runtime-is-unmeasured]]
· [[absence-needs-a-probe-that-could-see-presence]]
