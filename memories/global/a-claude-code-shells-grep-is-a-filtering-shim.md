---
name: a-claude-code-shells-grep-is-a-filtering-shim
description: "`grep` in a Claude Code shell is a function routing to a bundled ugrep with `--ignore-files --hidden -I --exclude-dir=.git` forced on, so a bare `grep -r` absence proof silently skips every gitignored and binary file (measured: 2 of 4 files holding the token), and its `-qv` answers `! grep -q` rather than \"some line did not match\", which makes a `grep -qv` gate clause UNSATISFIABLE on mixed input — call `/usr/bin/grep` for a census, and never write `-qv`"
metadata:
  node_type: memory
  scope: global
  type: reference
---

`grep` inside a Claude Code shell is not the system `grep`.
`which grep` prints a shell FUNCTION, which execs the Claude Code binary itself under `ARGV0=ugrep` (`/Users/your-org/.local/share/claude/versions/<version>`) with a fixed prefix of flags: `-G --ignore-files --hidden -I --encoding=UTF-8 --exclude-dir=.git --exclude-dir=.svn --exclude-dir=.hg --exclude-dir=.bzr --exclude-dir=.jj --exclude-dir=.sl`.
The function hands the call to the real `grep` only when an argument matches one of a few ugrep-specific patterns, so every ordinary invocation goes to the shim.
Two consequences bite, and both fail in the direction that reads green.

## A bare `grep -r` is not a census, because `--ignore-files` is forced on

`--ignore-files` makes the shim honour `.gitignore`, `-I` makes it skip binary files, and `--exclude-dir=.git` hides the object store.
None of that is visible in the command you wrote, so a sweep that is supposed to prove an absence quietly never looks at a large part of the tree.

**Measured 2026-11-29** in a fresh git repository holding the token `extPROBE_TOKEN` in four files — one tracked, one under a gitignored directory, one dotfile, one binary:

| probe | files found |
| --- | --- |
| `grep -rl extPROBE_TOKEN .` (the shim) | 2 — `tracked.txt`, `.dotfile.txt` |
| `/usr/bin/grep -rl extPROBE_TOKEN .` | 4 — both of those, plus `ignored/hidden.txt` and `binary.bin` |

A deny-list sweep, a "nothing references this symbol" claim, a secret scan or a necessity gate run with the bare word `grep` therefore measures the TRACKED, TEXT part of the tree and reports it as the whole.
Call `/usr/bin/grep` explicitly, or `command grep`, whenever the answer is an absence; `git grep` is fine when the tracked set really is the population, but say so.

## `-qv` means `! grep -q`, so a `grep -qv` clause is unsatisfiable on mixed input

The shim's `-q` reports whether the PATTERN matched anywhere; it does not report whether an inverted line was selected.
BSD and GNU `grep` answer the opposite question, and the two agree only on homogeneous input — which is never why anyone writes `-qv`.

**Measured 2026-11-29**, pattern `b`:

| input lines | shim `-qv` | `/usr/bin/grep -qv` |
| --- | --- | --- |
| `a`, `b` (mixed) | 1 | 0 |
| `b`, `b` (all match) | 1 | 1 |
| `a`, `a` (none match) | 0 | 0 |

The costly shape is a declared gate: a `done-check:` line ending `… | grep -qv "<the file to exclude>"` can never exit 0 while that file is among the hits, and a gate run only as a NEGATIVE control before dispatch passes for a broken check exactly as it does for unfinished work.
One such clause shipped in a your-extension-project handoff and another in a your-project brief, both found only when the work was finished and the close refused.

Do not write `-qv` at all.
Ask the question in the tool that owns it — `git grep -q <symbol> <rev> -- <dir> ':(exclude)<path>'` for "is it anywhere but there" — or drop the `-q` and test the output.
Prove the repair BOTH ways, since a clause that cannot pass and a clause that correctly refuses are byte-identical from the outside — `[[a-guard-must-be-satisfiable-not-just-failable]]`, `[[a-declared-gate-command-may-never-have-been-run]]`, `[[absence-needs-a-probe-that-could-see-presence]]`.
