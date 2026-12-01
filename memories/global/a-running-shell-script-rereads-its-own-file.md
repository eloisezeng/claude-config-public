---
name: a-running-shell-script-rereads-its-own-file
description: An `sh` script is read incrementally while it runs, so editing it mid-run splices new text into the live run and corrupts a result that still prints a plausible exit code.
metadata:
  type: feedback
scope: global
---

`sh` does not load a script into memory and then run it: it reads, parses and executes it in chunks, keeping a byte offset into the open file.
Editing that file while a run is in flight therefore changes what the SAME run executes from the next chunk onward, at an offset that has nothing to do with where your edit landed.

The failure is costly because it is not silent and not loud either, but PLAUSIBLE.
Measured 2026-11-27: a backgrounded mutation harness printed `MUTANT_EXIT=1` — exactly the kill its subject was supposed to produce — and then died with `syntax error near unexpected token '('` on a line of Python I had added to the script minutes earlier for an unrelated mutant.
The exit code read as a verdict about the code under test; it was an artifact of the edit.

**The rule.** Freeze the tool before you run it, and never edit a script a background job is executing.
`cp harness.sh harness-frozen.sh` and run the frozen copy, so later edits cannot reach the live run.
This is the same class as `[[an-armed-watcher-holds-its-boot-config]]` seen from the other side: a watcher holds the config it booted with, while a shell script holds nothing and re-reads everything.

**Reading a result from such a run.** Any output after the first edit is suspect, so discard the whole run rather than the tail — the exit code is the LAST thing printed and the most likely to be the edit's.
Re-run against the frozen copy and compare: a verdict that survives is a verdict.
A `MUTANT_EXIT` or `SUITE_EXIT` that arrives beside an interpreter syntax error is never a claim about the subject, and the in-copy control is what separates the two — see `[[a-control-must-match-the-probes-shape]]`.
