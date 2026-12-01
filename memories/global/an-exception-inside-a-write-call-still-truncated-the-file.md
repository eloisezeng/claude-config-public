---
name: an-exception-inside-a-write-call-still-truncated-the-file
description: A traceback from `open(p, "w").write(expr)` is NOT evidence the file is untouched — the handle truncates before `expr` is evaluated, so a NameError in the new text leaves a zero-byte file and an error that reads exactly like "nothing happened"
scope: global
metadata:
  type: feedback
---

An exception raised while BUILDING the text you meant to write is not an exception that prevented the write.
**`open(path, "w")` truncates the moment the handle is created, and the handle is created before the argument to `.write()` is evaluated.**
So `io.open(p, "w", encoding="utf-8").write(head + NEW)` with an undefined `NEW` leaves a **zero-byte file** and hands back a `NameError` — an error whose text names a variable and says nothing about the file, so it reads exactly like a script that did nothing.
The same holds for a shell `> file` redirect, whose truncation happens before the command on the left even starts.

**The rule.** Build the complete new text into a variable first, assert whatever you need about it, and open the destination for writing only once that variable exists.
Where the edit is a splice, read, splice and assert in one phase, then write in a second — never in one expression.

**The habit that makes it recoverable.** Before scripting an edit to an artifact that is not version controlled, copy it beside itself or into an archive directory.
`~/.claude/ops/` is not a git repository, `tmutil listlocalsnapshots /` printed no snapshot, and no `.dispatch` sibling carried the content, so the only surviving copy was the one in my own conversation from having read the file minutes earlier.

**What a rebuild from a paged read can and cannot promise.** It carries every sentence, number and sha, because those are in the read.
It cannot promise the exact blank-line placement at a page boundary, so say so in the artifact rather than letting the next reader assume byte fidelity.
Say it as a fact about the file, and in a file that tells a successor what to do, put it where they read it first — a rebuild notice they find after acting on the content is a notice that arrived too late.

Measured 2026-11-29: a 705-line, 71 KB handoff file holding five seats' measurements went to 0 bytes, and the traceback I read as "the exception fired before any write, so the file is untouched" was the opposite of what had happened.
